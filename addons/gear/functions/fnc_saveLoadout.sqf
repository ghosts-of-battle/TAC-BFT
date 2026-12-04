#include "script_component.hpp"
/*
 * Author: CPL.Brostrom.A
 * This function save players loadout
 *
 * Arguments:
 * 0: Unit <OBJECT>
 *
 * Return Value:
 * true or false <BOOL>
 *
 * Example:
 * [player] call tacbft_gear_fnc_saveLoadout
 *
 */

params [["_unit", objNull, [objNull]]];

// No radio-ID classes to strip back to their base any more (TFAR / ACRE, DEC1).
private _loadout = [_unit] call CBA_fnc_getLoadout;

_unit setVariable [QEGVAR(Gear,Loadout), _loadout];
_unit setVariable [QEGVAR(Gear,SavedLoadout), true];

// PAC keeps it too, per role, when that addon is loaded - one "save" for the player.
if (!isNil QEFUNC(pac,loadoutSave)) then {[_unit] call OPTFUNC(pac,loadoutSave)};

["Gear", "Loadout has been saved.", NOTE_GOOD] call TACBFTFUNC(notify,notify);

_unit getVariable [QEGVAR(Gear,SavedLoadout), false];
