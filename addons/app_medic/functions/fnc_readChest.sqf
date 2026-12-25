#include "script_component.hpp"
/*
 * Author: YonV
 * The patient page's CHEST line, off the loaded medical system: tension
 * pneumothorax, pneumothorax grade, hemothorax, and a chest seal as the note.
 * ACE alone keeps no chest and says so.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 *
 * Return Value:
 * [label, value, note, hot] <ARRAY>
 *
 * Example:
 * [_unit] call tacbft_app_medic_fnc_readChest
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]]];

private _vars = switch (GVAR(system)) do {
    case SYS_ACM: {[ACMV_TPTX, ACMV_PTX, ACMV_HTX, ACMV_CHEST_SEAL]};
    case SYS_KAT: {[KATV_TPTX, KATV_PTX, KATV_HTX, KATV_CHEST_SEAL]};
    default {[]};
};
if (_vars isEqualTo []) exitWith {["CHEST", "--", NOTE_NOT_MODELLED, false]};
_vars params ["_tension", "_grade", "_hemo", "_seal"];

private _found = [];
private _ptx = _unit getVariable [_grade, 0];
if !(_ptx isEqualType 0) then {_ptx = 0};
switch (true) do {
    case ((_unit getVariable [_tension, false]) isEqualTo true): {_found pushBack "TENSION PNEUMOTHORAX"};
    case (_ptx > 0): {_found pushBack format ["PNEUMOTHORAX GR %1", _ptx]};
};
// ACM keeps the hemothorax as a number, KAT as a flag.
private _htx = _unit getVariable [_hemo, 0];
if (_htx isEqualType 0) then {_htx = _htx > 0};
if (_htx isEqualTo true) then {_found pushBack "HEMOTHORAX"};

[
    "CHEST",
    [_found joinString " + ", "CLEAR"] select (_found isEqualTo []),
    ["", "CHEST SEAL ON"] select ((_unit getVariable [_seal, false]) isEqualTo true),
    _found isNotEqualTo []
]
