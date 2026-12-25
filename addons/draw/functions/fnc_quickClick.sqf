#include "script_component.hpp"
/*
 * Author: YonV
 * A press on the map while a quick drop is armed (FUNC(quickPanel)): the armed
 * mark is dropped there, with the label typed in DROP MARK's box, and quick
 * drop disarms. Anything else is left to the map's other handlers. Not the
 * release of a press that opened the radial menu. It disarms a frame later,
 * so the map's other press handlers of this same press see it armed and leave
 * it alone (the tap wheel, tacbft_bft_fnc_mapClick and
 * tacbft_devices_fnc_mfTap, does not open over the mark just dropped).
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
 * _map ctrlAddEventHandler ["MouseButtonClick", {_this call tacbft_draw_fnc_quickClick}]
 *
 * Public: No
 */

params ["_map", "_button", "_mx", "_my"];

private _armed = uiNamespace getVariable [QGVAR(quickArmed), 0];
if (_armed isEqualTo 0 || _button isNotEqualTo MOUSE_LEFT || {[] call EFUNC(tacpad,radialBusy)}) exitWith {};
private _state = [] call FUNC(barState);
[_map ctrlMapScreenToWorld [_mx, _my], _armed, _state getOrDefault [QUICK_KEY_TEXT, ""]] call FUNC(quickDrop);
_state set [QUICK_KEY_TEXT, ""];
{uiNamespace setVariable [QGVAR(quickArmed), 0]} call CBA_fnc_execNextFrame;
[] call FUNC(barRedraw);
