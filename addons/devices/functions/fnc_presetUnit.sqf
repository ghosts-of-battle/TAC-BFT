#include "script_component.hpp"
/*
 * Author: YonV
 * The server's unit (CBA setting tacbft_devices_unit) at start: when it is not the
 * unit the player's preset was set for, the preset is set again with the new unit
 * and his own role (FUNC(presetApply)). A player who has no saved role yet is asked
 * by the first boot setup (FUNC(setup)).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Set <BOOL>
 *
 * Example:
 * [] call tacbft_devices_fnc_presetUnit
 *
 * Public: No
 */

if (!hasInterface) exitWith {false};
(profileNamespace getVariable [PRESET_PROFILE, ["", ""]]) params [["_unitId", "", [""]], ["_roleId", "", [""]]];
if (_roleId isEqualTo "" || _unitId isEqualTo GVAR(unit)) exitWith {false};
[GVAR(unit), _roleId] call FUNC(presetApply)
