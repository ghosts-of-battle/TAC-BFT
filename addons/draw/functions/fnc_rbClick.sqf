#include "script_component.hpp"
/*
 * Author: YonV
 * A press on the map while a new range and bearing line is armed (step 7,
 * FUNC(rbPanel)): the first press is its first end, the second its other end
 * and the line is made. A press on a track ends on its unit (FUNC(rbEnd)).
 *
 * Arguments (MouseButtonClick event):
 * 0: The map <CONTROL>
 * 1: Button <NUMBER>
 * 2: x <NUMBER>
 * 3: y <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * _map ctrlAddEventHandler ["MouseButtonClick", {_this call tacbft_draw_fnc_rbClick}]
 *
 * Public: No
 */

params ["_map", "_button", "_mx", "_my"];

private _arm = uiNamespace getVariable [QGVAR(rbArm), false];
if (_arm isEqualTo false || _button isNotEqualTo MOUSE_LEFT || {[] call EFUNC(tacpad,radialBusy)}) exitWith {};
private _end = [_map, [_mx, _my]] call FUNC(rbEnd);
if (_arm isEqualTo true) exitWith {
    uiNamespace setVariable [QGVAR(rbArm), [_end]];
    [] call FUNC(barRedraw);
};
uiNamespace setVariable [QGVAR(rbArm), false];
[_arm # 0, _end] call FUNC(rbAdd);
