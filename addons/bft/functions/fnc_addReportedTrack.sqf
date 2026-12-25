#include "script_component.hpp"
/*
 * Author: YonV
 * Adds a track a person reported - a SPOT, a map mark
 * (docs/DESIGN_BFT_FUNCTIONS.md section 7). Synced to everybody: a client
 * names the track and hands it to the server, which keeps the list
 * (tacbft_bft_reported) and broadcasts it, JIP included. A reported track
 * never goes stale; it shows its age and stays until cleared (FUNC(clearTrack)).
 *
 * Arguments:
 * 0: Kind: "hostile", "neutral" or "unknown" <STRING>
 * 1: Position <ARRAY>
 * 2: Type, for example "inf" or "armor" (optional) <STRING>
 * 3: Reporter's call sign (optional) <STRING>
 * 4: Track id (optional; a client generates one) <STRING>
 *
 * Return Value:
 * Track id, or "" when refused <STRING>
 *
 * Example:
 * ["hostile", screenToWorld [0.5, 0.5], "armor"] call tacbft_bft_fnc_addReportedTrack
 *
 * Public: Yes
 */

params [
    ["_kind", KIND_UNKNOWN, [""]],
    ["_pos", [], [[]], [2, 3]],
    ["_type", TYPE_FALLBACK, [""]],
    ["_source", "", [""]],
    ["_id", "", [""]]
];

if !(_kind in KINDS_REPORTED) exitWith {
    WARNING_1("addReportedTrack: '%1' is not a reported kind",_kind);
    ""
};
if (_pos isEqualTo []) exitWith {""};
if (_source isEqualTo "" && {hasInterface}) then {_source = groupId group ACE_player};
if (_id isEqualTo "") then {
    GVAR(reportSerial) = GVAR(reportSerial) + 1;
    _id = format ["r%1_%2", clientOwner, GVAR(reportSerial)];
};

if (!isServer) exitWith {
    [QGVAR(addReported), [_kind, _pos, _type, _source, _id]] call CBA_fnc_serverEvent;
    _id
};

private _reported = missionNamespace getVariable [QGVAR(reported), []];
_reported pushBack [_id, _kind, _source, _pos, 0, CBA_missionTime, true, _type, objNull, 0, SOURCE_PERSON, false, 1, 0, 0, ""];
GVAR(reported) = _reported;
publicVariable QGVAR(reported);
_id
