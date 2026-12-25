#include "script_component.hpp"
/*
 * Author: YonV
 * STEER: goes to the tasking's next point and sets it as the player's nav target
 * (tacbft_draw_fnc_navSet), so the map, the watch and the phone lead there too.
 *
 * Arguments:
 * 0: Thread id <STRING>
 * 1: The tasking's points (tacbft_flight_fnc_points) <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_thread, _points] call tacbft_app_task_fnc_steer
 *
 * Public: No
 */

params [["_thread", "", [""]], ["_points", [], [[]]]];
if (_points isEqualTo []) exitWith {};

// The first press steers to the point shown, the next ones go on.
private _at = ((GVAR(steerAt) getOrDefault [_thread, -1]) + 1) mod count _points;
GVAR(steerAt) set [_thread, _at];
[((_points select _at) # 1) select [0, 2]] call EFUNC(draw,navSet);
