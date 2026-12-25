#include "script_component.hpp"
/*
 * Author: YonV
 * Changes one field of a reported track, for everybody (the MARKER action,
 * DESIGN_BFT_UI.md section 8.2, DESIGN_BFT_FUNCTIONS.md section 7): its type,
 * its size (echelon, an index into ECHELON_NAMES) or its note. A sampled
 * track cannot be edited.
 *
 * Arguments:
 * 0: Track id <STRING>
 * 1: Field: "type", "echelon" or "note" <STRING>
 * 2: Value: a MARKER_TYPES type, an echelon index, or the note <STRING or NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["r3_1", "type", "armor"] call tacbft_bft_fnc_editTrack
 *
 * Public: Yes
 */

params [["_id", "", [""]], ["_field", "", [""]], ["_value", "", ["", 0]]];

private _index = switch (_field) do {
    case "type": {[-1, TRACK_TYPE] select (_value isEqualType "" && {_value in MARKER_TYPES})};
    case "echelon": {[-1, TRACK_ECHELON] select (_value isEqualType 0 && {_value >= 0 && _value < count ECHELON_NAMES})};
    case "note": {[-1, TRACK_NOTE] select (_value isEqualType "")};
    default {-1};
};
if (_id isEqualTo "" || _index < 0) exitWith {};
if (!isServer) exitWith {
    [QGVAR(editReported), [_id, _field, _value]] call CBA_fnc_serverEvent;
};

private _reported = missionNamespace getVariable [QGVAR(reported), []];
private _i = _reported findIf {(_x select TRACK_ID) isEqualTo _id};
if (_i < 0) exitWith {};
private _rec = _reported select _i;
// An older, shorter record grows to hold the field.
if (count _rec <= TRACK_NOTE) then {
    {if (count _rec <= _forEachIndex + TRACK_SUSPECTED) then {_rec pushBack _x}} forEach [false, 1, 0, 0, ""];
};
_rec set [_index, _value];
GVAR(reported) = _reported;
publicVariable QGVAR(reported);
