#include "script_component.hpp"
/*
 * Author: YonV
 * The DETAILS lines for a track (DESIGN_BFT_UI.md section 8). Friendly:
 * call sign, unit, role, speed, heading, report age. Enemy: type, source,
 * report age. All from the track record - what was last reported, not where
 * the thing is now.
 *
 * Arguments:
 * 0: Hit [id, kind, object, pos] <ARRAY>
 *
 * Return Value:
 * Lines <ARRAY> of <STRING>
 *
 * Example:
 * [_hit] call tacbft_bft_fnc_details
 *
 * Public: No
 */

params [["_hit", [], [[]]]];
_hit params [["_id", ""], ["_kind", ""], ["_object", objNull]];

private _rec = [_id] call FUNC(trackById);
if (_rec isEqualTo []) exitWith {["NO RECORD"]};

private _age = [CBA_missionTime - (_rec select TRACK_LAST)] call FUNC(ageText);
// Runway: name, numbers, heading, length, elevation. Helipad: name and pad
// number, heading, elevation (section 8.4).
if (_kind isEqualTo KIND_RUNWAY) exitWith {
    (_rec select TRACK_EXTRA) params ["_length", "_numbers"];
    [
        format ["NAME  %1", toUpper (_rec select TRACK_CALLSIGN)],
        format ["RUNWAY  %1", _numbers],
        format ["HEADING  %1", [round (_rec select TRACK_DIR), 3] call CBA_fnc_formatNumber],
        format ["LENGTH  %1 M", round _length],
        format ["ELEV  %1 M", round (_rec param [TRACK_ALT, 0])]
    ]
};
if (_kind isEqualTo KIND_HELIPAD) exitWith {[
    format ["PAD  %1", _rec select TRACK_CALLSIGN],
    format ["HEADING  %1", [round (_rec select TRACK_DIR), 3] call CBA_fnc_formatNumber],
    format ["ELEV  %1 M", round (_rec param [TRACK_ALT, 0])],
    format ["GRID  %1", mapGridPosition (_rec select TRACK_POS)]
]};
if (_kind in KINDS_REPORTED) exitWith {
    private _lines = [
        format ["TYPE  %1", toUpper (_rec select TRACK_TYPE)],
        format ["SOURCE  %1", [_rec select TRACK_CALLSIGN, "-"] select ((_rec select TRACK_CALLSIGN) isEqualTo "")],
        format ["AGE  %1", _age]
    ];
    private _echelon = _rec param [TRACK_ECHELON, 0];
    if (_echelon > 0) then {_lines pushBack format ["SIZE  %1", (ECHELON_NAMES) select _echelon]};
    private _note = _rec param [TRACK_NOTE, ""];
    if (_note isNotEqualTo "") then {_lines pushBack format ["NOTE  %1", toUpper _note]};
    _lines
};

private _unit = _object;
if (!isNull _object && {!(_object isKindOf "CAManBase")}) then {_unit = effectiveCommander _object};
private _role = if (isNull _unit) then {"-"} else {
    private _r = roleDescription _unit;
    [_r, getText (configOf _unit >> "displayName")] select (_r isEqualTo "")
};
[
    format ["CALLSIGN  %1", _rec select TRACK_CALLSIGN],
    format ["UNIT  %1", [groupId group _unit, "-"] select (isNull _unit)],
    format ["ROLE  %1", toUpper _role],
    format ["SPEED  %1 KM/H", [round (abs speed _object), 0] select (isNull _object)],
    format ["HEADING  %1", round (_rec select TRACK_DIR)],
    format ["AGE  %1", _age]
]
