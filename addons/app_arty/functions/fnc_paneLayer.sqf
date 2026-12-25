#include "script_component.hpp"
/*
 * Author: YonV
 * ARTY's layer on MAP FIRST's map while it is open (docs/new/
 * PLAN_ATAK_STYLE.md step 15): the gun marked, the target (GVAR(artyTarget))
 * ringed with range and bearing from you, the gun-target line, and an impact
 * ring round the target (PANE_IMPACT_M).
 *
 * Arguments:
 * 0: The map <CONTROL>
 *
 * Return Value:
 * Things to draw, as tacbft_tacpad_fnc_registerPaneLayer has them <ARRAY>
 *
 * Example:
 * [_map] call tacbft_app_arty_fnc_paneLayer
 *
 * Public: No
 */

private _items = [];
private _gun = [] call FUNC(gun);
if (!isNull _gun) then {_items pushBack ["mark", _gun, PANE_GUN]};
if (GVAR(artyTarget) isEqualTo []) exitWith {_items};
_items pushBack ["circle", GVAR(artyTarget), PANE_IMPACT_M];
if (!isNull _gun) then {_items pushBack ["line", _gun, GVAR(artyTarget)]};
_items pushBack ["pick", GVAR(artyTarget), PANE_TARGET];
_items
