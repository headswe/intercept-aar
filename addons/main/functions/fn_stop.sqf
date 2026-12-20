/*
 * Writes the end record and closes the file. Event handlers stay but do nothing afterwards.
 *
 * Arguments: 0: reason <STRING>
 */
params [["_reason", "stopped"]];
if (!aar_active) exitWith {};

private _fields = ["reason", toJSON _reason, "entities", toJSON (aar_nextId - 1), "projectiles", toJSON (aar_nextPid - 1)];
// TMF admin menu custom ending: [title, subtext]
private _text = missionNamespace getVariable ["tmf_common_endMissionText", []];
if (_text isEqualType [] && {_text isNotEqualTo []}) then {
    _text params [["_title", "", [""]], ["_subtext", "", [""]]];
    _fields append ["end_title", toJSON _title, "end_text", toJSON _subtext];
};
["end", _fields] call aar_fnc_rec;
[] call aar_fnc_flush;
aar_active = false;
"arma_aar" callExtension ["close", []];
diag_log format ["[AAR] stopped (%1), wrote %2", _reason, aar_path];
