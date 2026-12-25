#include "script_component.hpp"
/*
 * Author: YonV
 * The role pressed on the first boot setup (FUNC(setup)): sets the preset with the
 * mission's unit (FUNC(presetApply)), closes the setup and opens the tablet again
 * with it.
 *
 * Arguments:
 * 0: Role id, from PRESET_ROLES <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["medic"] call tacbft_devices_fnc_setupPick
 *
 * Public: No
 */

params [["_role", "", [""]]];

[GVAR(unit), _role] call FUNC(presetApply);
// Next frame: the press is still running on a control the close deletes.
[{
    (uiNamespace getVariable [QGVAR(setupDisplay), displayNull]) closeDisplay 1;
    [] call FUNC(tabletReopen);
}] call CBA_fnc_execNextFrame;
