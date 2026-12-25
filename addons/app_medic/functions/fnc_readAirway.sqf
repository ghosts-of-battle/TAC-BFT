#include "script_component.hpp"
/*
 * Author: YonV
 * The patient page's AIRWAY line, off the loaded medical system. ACE alone
 * keeps no airway and says so.
 *
 * ACM: vomit or blood in the airway, airway collapse; oral / nasal adjuncts
 * and a surgical airway as the note. KAT: kat_airway_obstruction (vomit) and
 * kat_airway_occluded; the airway item in place, head tilt and recovery
 * position as the note.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 *
 * Return Value:
 * [label, value, note, hot] <ARRAY>
 *
 * Example:
 * [_unit] call tacbft_app_medic_fnc_readAirway
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]]];

private _state = "CLEAR";
private _notes = [];
switch (GVAR(system)) do {
    case SYS_ACM: {
        _state = switch (true) do {
            case ((_unit getVariable [ACMV_VOMIT, 0]) > 0): {"OBSTRUCTED - VOMIT"};
            case ((_unit getVariable [ACMV_BLOOD_AIRWAY, 0]) > 0): {"OBSTRUCTED - BLOOD"};
            case ((_unit getVariable [ACMV_COLLAPSE, 0]) > 0): {"COLLAPSING"};
            default {"CLEAR"};
        };
        _notes = [_unit getVariable [ACMV_ORAL, ""], _unit getVariable [ACMV_NASAL, ""]] select {_x isEqualType "" && _x isNotEqualTo ""};
        if ((_unit getVariable [ACMV_SURGICAL, false]) isEqualTo true) then {_notes pushBack "CRIC"};
    };
    case SYS_KAT: {
        _state = switch (true) do {
            case ((_unit getVariable [KATV_OBSTRUCTION, false]) isEqualTo true): {"OBSTRUCTED"};
            case ((_unit getVariable [KATV_OCCLUDED, false]) isEqualTo true): {"OCCLUDED"};
            default {"CLEAR"};
        };
        private _item = _unit getVariable [KATV_AIRWAY_ITEM, ""];
        if (_item isEqualType "" && _item isNotEqualTo "") then {_notes pushBack toUpper _item};
        if ((_unit getVariable [KATV_OVERSTRETCH, false]) isEqualTo true) then {_notes pushBack "HEAD TILT"};
        if ((_unit getVariable [KATV_RECOVERY, false]) isEqualTo true) then {_notes pushBack "RECOVERY"};
    };
    default {
        _state = "--";
        _notes = [NOTE_NOT_MODELLED];
    };
};

["AIRWAY", _state, _notes joinString " / ", !(_state in ["CLEAR", "--"])]
