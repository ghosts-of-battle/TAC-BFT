#include "script_component.hpp"
/*
 * Author: YonV
 * A press on the map while the panel is open (the old console's keys):
 * - a press: picks what is nearest it, of the left tab's things;
 * - SHIFT: sends the man picked there (his vehicle with him if he drives it);
 * - SHIFT + CTRL: sends his whole group there (two presses);
 * - ALT: takes you to what is nearest the press, or to the man picked.
 *
 * Arguments:
 * 0: The map <CONTROL>
 * 1: Button <NUMBER>
 * 2: x <NUMBER>
 * 3: y <NUMBER>
 * 4: Shift <BOOL>
 * 5: Ctrl <BOOL>
 * 6: Alt <BOOL>
 *
 * Return Value:
 * None
 *
 * Example:
 * _this call tacbft_app_adminpanel_fnc_mapClick
 *
 * Public: No
 */

params ["_map", "_button", "_mx", "_my", "_shift", "_ctrl", "_alt"];

if (_button isNotEqualTo 0) exitWith {};
if ((uiNamespace getVariable [QEGVAR(tacpad,appCurrent), ""]) isNotEqualTo APP_ID) exitWith {};

// A map spot has no height: FUNC(safePos) finds the surface there.
private _world = (_map ctrlMapScreenToWorld [_mx, _my]) select [0, 2];
private _near = [_map, [_mx, _my]] call FUNC(nearest);

switch (true) do {
    case (_alt): {
        private _to = [_near, GVAR(target)] select (isNull _near);
        if (isNull _to) exitWith {};
        ["send", player, [getPosATL _to, _to]] call FUNC(act);
    };
    case (_shift && _ctrl): {
        if (isNull GVAR(target)) exitWith {};
        if !(["sendGroup"] call FUNC(armed)) exitWith {};
        ["sendGroup", GVAR(target), [_world]] call FUNC(act);
    };
    case (_shift): {
        if (isNull GVAR(target)) exitWith {};
        ["send", GVAR(target), [_world]] call FUNC(act);
    };
    default {
        if (isNull _near) exitWith {};
        GVAR(target) = _near;
        GVAR(fpsAsked) = -1;
        uiNamespace setVariable [QGVAR(page), ""];
        [] call FUNC(redraw);
    };
};
