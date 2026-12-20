/*
 * TMF fields that follow a unit's group: the ORBAT node the group sits under, the group's TMF
 * group marker (its text, e.g. "A1", and its icon and size textures), and with TMF's ACRE2 radio networks the
 * network the unit is on and the channels TMF puts it on (indexes into that network's channels
 * in the radio_nets record).
 *
 * Arguments: unit <OBJECT>
 * Returns: [key, json, ...] <ARRAY>
 */
private _group = group _this;
private _fields = [];
// Units sit under their group's node; TMF falls back to the team's root node when it is unset.
private _parent = _group getVariable ["TMF_OrbatParent", -1];
if (_parent isNotEqualTo -1) then { _fields append ["orbat", toJSON _parent] };

// TMF_groupMarker: [icon texture, marker text, size texture], sometimes saved as a string.
private _marker = _group getVariable ["TMF_groupMarker", []];
if (_marker isEqualType "") then { _marker = if (_marker isEqualTo "") then { [] } else { parseSimpleArray _marker } };
// Groups from TMF's respawn menu have no TMF_groupMarker; TMF keeps their marker in
// tmf_respawn_respawnedGroupsMarkerData as [group variable, text, marker type, colour] and draws
// them as their own ORBAT roots, so group_respawn says not to put them under a team.
if (_marker isEqualTo []) then {
    private _respawned = missionNamespace getVariable ["tmf_respawn_respawnedGroupsMarkerData", []];
    if !(_respawned isEqualType []) exitWith {};
    private _i = _respawned findIf { _x isEqualType [] && {(missionNamespace getVariable [_x param [0, "", [""]], grpNull]) isEqualTo _group} };
    if (_i < 0) exitWith {};
    (_respawned select _i) params ["", ["_text", "", [""]], ["_type", -1, [0]], ["_colour", -1, [0]]];
    // The texture as TMF's respawn menu builds it (fnc_respawnGroupMarkerUpdate), with the extension.
    private _symbol = if (_type < 0) then { "" } else { ((missionNamespace getVariable ["tmf_respawn_respawnMenuMarkers", []]) param [_type, []]) param [2, ""] };
    private _fill = if (_colour < 0) then { "" } else { ((missionNamespace getVariable ["tmf_respawn_respawnMenuMarkerColours", []]) param [_colour, []]) param [2, ""] };
    private _icon = if (_symbol isEqualTo "" || {_fill isEqualTo ""}) then { "" } else { "x\tmf\addons\orbat\textures\" + _fill + "_" + _symbol + ".paa" };
    _marker = [_icon, _text, ""];
    _fields append ["group_respawn", "true"];
};
if (_marker isEqualType []) then {
    _marker params [["_icon", ""], ["_short", ""], ["_size", ""]];
    if (_short isEqualType "" && {_short isNotEqualTo ""}) then { _fields append ["group_short", toJSON _short] };
    if (_icon isEqualType "" && {_icon isNotEqualTo ""}) then {
        _fields append ["group_icon", toJSON _icon];
        if (_size isEqualType "" && {_size isNotEqualTo ""}) then { _fields append ["group_size", toJSON _size] };
    };
};

if (aar_tmfNets isNotEqualTo [] && {!isNil "TMF_acre2_fnc_unitToPreset"}) then {
    private _net = [_this] call TMF_acre2_fnc_unitToPreset;
    if (_net < 0) exitWith {};
    _fields append ["radio_net", toJSON _net];
    // Same rules as TMF's client init: the channel's conditions, or the channel listed on the
    // unit, its group, or (for the leader) the group's leader list.
    private _list = {
        params ["_entity", "_var"];
        private _value = _entity getVariable [_var, []];
        if (_value isEqualType "") then { _value = if (_value isEqualTo "") then { [] } else { parseSimpleArray _value } };
        [[], _value] select (_value isEqualType [])
    };
    private _assigned = ([_this, "TMF_Channellist"] call _list) + ([_group, "TMF_Channellist"] call _list);
    if (leader _group == _this) then { _assigned append ([_group, "TMF_ChannellistLeader"] call _list) };
    private _channels = [];
    {
        private _conditions = _x param [3, []];
        if (_forEachIndex in _assigned || {[_this, _conditions] call TMF_common_fnc_evaluateCondArray}) then { _channels pushBack _forEachIndex };
    } forEach ((aar_tmfNets select _net) param [1, []]);
    _fields append ["radio_channels", toJSON _channels];
};
_fields
