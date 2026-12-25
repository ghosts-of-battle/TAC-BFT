#include "script_component.hpp"
/*
 * Author: YonV
 * SQUAD's layer on MAP FIRST's map while it is open (docs/new/
 * PLAN_ATAK_STYLE.md step 15): each living man of your squad marked with his
 * name, the squad's spread - a ring round the middle of them out to the
 * farthest - and the picked man (tacbft_tacpad_apps_squadSelected) ringed.
 *
 * Arguments:
 * 0: The map <CONTROL>
 *
 * Return Value:
 * Things to draw, as tacbft_tacpad_fnc_registerPaneLayer has them <ARRAY>
 *
 * Example:
 * [_map] call tacbft_app_squad_fnc_paneLayer
 *
 * Public: No
 */

private _men = (units group (call CBA_fnc_currentUnit)) select {alive _x};
if (_men isEqualTo []) exitWith {[]};
private _items = _men apply {["mark", _x, name _x]};

private _sum = [0, 0];
{
    private _p = getPosASL _x;
    _sum = [(_sum # 0) + (_p # 0), (_sum # 1) + (_p # 1)];
} forEach _men;
private _middle = [(_sum # 0) / count _men, (_sum # 1) / count _men];
private _spread = 0;
{_spread = _spread max (_middle distance2D (getPosASL _x))} forEach _men;
if (count _men > 1) then {_items pushBack ["circle", _middle, _spread]};

private _picked = EGVAR(tacpad_apps,squadSelected);
if (!isNull _picked && {alive _picked}) then {_items pushBack ["pick", _picked, name _picked]};
_items
