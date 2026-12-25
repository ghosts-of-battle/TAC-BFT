#include "script_component.hpp"
/*
 * Author: YonV
 * Closes the open icon menu, if any.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_bft_fnc_menuClose
 *
 * Public: No
 */

private _menu = uiNamespace getVariable [QGVAR(menu), controlNull];
if (!isNull _menu) then {ctrlDelete _menu};
uiNamespace setVariable [QGVAR(menu), controlNull];
