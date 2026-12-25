#include "script_component.hpp"
/*
 * Author: YonV
 * Gives a map the radial menu (docs/new/PLAN_ATAK_STYLE.md, step 2, A3): a
 * left press held RADIAL_HOLD_S without moving opens it on that point. A press
 * let go sooner, or one that moves, is an ordinary press. ESC on the map's
 * display closes it. A host opts in by calling this on its map - the MAP FIRST
 * tablet does (tacbft_devices_fnc_onLoad).
 *
 * While the draw bar is up every press is the bar's: it never opens then.
 *
 * Arguments:
 * 0: The map <CONTROL>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_map] call tacbft_tacpad_fnc_radialAttach
 *
 * Public: Yes
 */

params [["_map", controlNull, [controlNull]]];

if (isNull _map || {_map getVariable [QGVAR(radialAttached), false]}) exitWith {};
_map setVariable [QGVAR(radialAttached), true];

_map ctrlAddEventHandler ["MouseButtonDown", {
    params ["_map", "_button", "_mx", "_my", "_shift", "_ctrl", "_alt"];
    _map setVariable [QGVAR(radialPress), []];
    // The radial's range line goes on the next press (tacbft_draw_fnc_rbClearTemp).
    if (!isNil QEFUNC(draw,rbClearTemp)) then {[] call EFUNC(draw,rbClearTemp)};
    if (_button isNotEqualTo 0 || {_shift || _ctrl || _alt} || {[] call FUNC(radialBusy)}) exitWith {};
    private _token = diag_tickTime;
    _map setVariable [QGVAR(radialPress), [_token, [_mx, _my]]];
    [{
        params ["_map", "_token"];
        if (isNull _map) exitWith {};
        (_map getVariable [QGVAR(radialPress), []]) params [["_pressed", -1], ["_at", [0, 0]]];
        if (_pressed isNotEqualTo _token) exitWith {};
        _map setVariable [QGVAR(radialPress), []];
        if (!isNil QEFUNC(draw,barActive) && {[] call EFUNC(draw,barActive)}) exitWith {};
        [_map, _at] call FUNC(radialOpen);
    }, [_map, _token], RADIAL_HOLD_S] call CBA_fnc_waitAndExecute;
}];
_map ctrlAddEventHandler ["MouseButtonUp", {
    params ["_map", "_button"];
    if (_button isEqualTo 0) then {_map setVariable [QGVAR(radialPress), []]};
}];
_map ctrlAddEventHandler ["MouseMoving", {
    params ["_map", "_mx", "_my", "_over"];
    // The box of what the mouse is on (FUNC(pointBox)).
    [_map, [[], [_mx, _my]] select _over] call FUNC(pointBox);
    (_map getVariable [QGVAR(radialPress), []]) params [["_pressed", -1], ["_at", [0, 0]]];
    if (_pressed < 0) exitWith {};
    if (abs ((_mx - (_at # 0)) / pixelW) > RADIAL_MOVE_PX || {abs ((_my - (_at # 1)) / pixelH) > RADIAL_MOVE_PX}) then {
        _map setVariable [QGVAR(radialPress), []];
    };
}];

// Still: the last place moved to, drawn once the wait is over.
_map ctrlAddEventHandler ["MouseHolding", {
    params ["_map", "_mx", "_my", "_over"];
    if (_over) then {[_map, [_mx, _my]] call FUNC(pointBox)};
}];
_map ctrlAddEventHandler ["MouseExit", {
    params ["_map"];
    [_map, []] call FUNC(pointBox);
}];

private _display = ctrlParent _map;
if (!isNull _display && {!(_display getVariable [QGVAR(radialKeyWired), false])}) then {
    _display setVariable [QGVAR(radialKeyWired), true];
    _display displayAddEventHandler ["KeyDown", {
        params ["", "_key"];
        _key isEqualTo KEY_ESCAPE && {[] call FUNC(radialClose)}
    }];
};
