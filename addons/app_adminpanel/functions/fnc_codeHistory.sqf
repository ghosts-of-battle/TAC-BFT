#include "script_component.hpp"
/*
 * Author: YonV
 * Steps through the code box's earlier runs.
 *
 * Arguments:
 * 0: -1 for older, 1 for newer <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [-1] call tacbft_app_adminpanel_fnc_codeHistory
 *
 * Public: No
 */

params [["_step", -1, [0]]];

private _count = count GVAR(history);
if (_count isEqualTo 0) exitWith {};
private _at = [GVAR(historyAt), _count] select (GVAR(historyAt) < 0);
_at = ((_at + _step) max 0) min (_count - 1);
GVAR(historyAt) = _at;
GVAR(code) = GVAR(history) # _at;
[] call FUNC(redraw);
