#include "script_component.hpp"
/*
 * Author: YonV
 * The tasking's points on the map while TASK is open, joined in order, the one
 * steered to picked.
 *
 * Arguments:
 * 0: The map <CONTROL>
 *
 * Return Value:
 * Things to draw, as tacbft_tacpad_fnc_registerPaneLayer has them <ARRAY>
 *
 * Example:
 * [_map] call tacbft_app_task_fnc_paneLayer
 *
 * Public: No
 */

([[] call EFUNC(flight,aircraft)] call EFUNC(flight,task)) params ["_row", "", "_count"];
if (_count isEqualTo 0) exitWith {[]};

private _thread = _row get "threadId";
([_thread] call EFUNC(flight,taskBody)) params ["_card", "_values"];
private _points = [_row, _card, _values] call EFUNC(flight,points);
private _steer = (GVAR(steerAt) getOrDefault [_thread, 0]) max 0;
private _ink = ["ink"] call EFUNC(tacpad,theme);
private _out = [];
{
    _x params ["_name", "_pos"];
    if (_forEachIndex > 0) then {_out pushBack ["line", (_points select (_forEachIndex - 1)) # 1, _pos, _ink]};
    _out pushBack ([["mark", _pos, _name, _ink], ["pick", _pos, _name]] select (_forEachIndex isEqualTo _steer));
} forEach _points;
_out
