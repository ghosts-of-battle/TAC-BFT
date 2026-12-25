#include "script_component.hpp"
/*
 * Author: YonV
 * Takes the radial menu down, if it is up.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Was open <BOOL>
 *
 * Example:
 * [] call tacbft_tacpad_fnc_radialClose
 *
 * Public: Yes
 */

private _group = uiNamespace getVariable [QGVAR(radial), controlNull];
uiNamespace setVariable [QGVAR(radial), controlNull];
if (isNull _group) exitWith {false};
[ctrlParent _group] call FUNC(helpHide);
ctrlDelete _group;
GVAR(radialChanged) = diag_tickTime;
true
