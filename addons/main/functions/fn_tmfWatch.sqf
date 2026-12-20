/*
 * TMF state kept in mission variables rather than on groups or units, checked every snapshot.
 *
 * Groups made by TMF's respawn menu (the admin menu's respawn waves) have no TMF_groupMarker or
 * TMF_OrbatParent. Their marker is in tmf_respawn_respawnedGroupsMarkerData, which the server
 * fills about two seconds after the group exists, so the group record written when a unit joined
 * had no marker yet. When the list gains an entry, each member gets a group record again, now with
 * the marker (aar_fnc_tmfGroupFields reads it).
 *
 * The admin menu's custom ending sets tmf_common_endMissionText, [title, subtext], just before
 * ending the mission. It is written as an end_text record; aar_fnc_stop also puts it on `end`,
 * in case the mission ends before the next snapshot.
 */
private _data = missionNamespace getVariable ["tmf_respawn_respawnedGroupsMarkerData", []];
if (_data isEqualType [] && {_data isNotEqualTo aar_tmfRespawnMarkers}) then {
    private _new = _data - aar_tmfRespawnMarkers;
    aar_tmfRespawnMarkers = +_data;
    {
        private _group = missionNamespace getVariable [_x param [0, ""], grpNull];
        if (!(_group isEqualType grpNull) || {isNull _group}) then { continue };
        {
            private _id = _x getVariable ["aar_id", 0];
            if (_id == 0) then { continue };
            ["group", ["unit", toJSON _id, "group", toJSON groupId _group, "side", toJSON str side _group]
                + (_x call aar_fnc_tmfGroupFields)] call aar_fnc_rec;
        } forEach units _group;
    } forEach _new;
};

private _text = missionNamespace getVariable ["tmf_common_endMissionText", []];
if (_text isEqualType [] && {_text isNotEqualTo []} && {_text isNotEqualTo aar_tmfEndText}) then {
    aar_tmfEndText = +_text;
    _text params [["_title", "", [""]], ["_subtext", "", [""]]];
    ["end_text", ["title", toJSON _title, "text", toJSON _subtext]] call aar_fnc_rec;
};
