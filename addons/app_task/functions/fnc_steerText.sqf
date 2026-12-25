#include "script_component.hpp"
/*
 * Author: YonV
 * The way to the point steered to: bearing, distance, and the time at the speed
 * flown now.
 *
 * Arguments:
 * 0: Aircraft <OBJECT>
 * 1: Thread id <STRING>
 * 2: The tasking's points (tacbft_flight_fnc_points) <ARRAY>
 *
 * Return Value:
 * 0: The point's name, "" for none <STRING>
 * 1: The way there <STRING>
 *
 * Example:
 * ([_vehicle, _thread, _points] call tacbft_app_task_fnc_steerText) params ["_name", "_way"]
 *
 * Public: No
 */

params [["_vehicle", objNull, [objNull]], ["_thread", "", [""]], ["_points", [], [[]]]];
if (_points isEqualTo []) exitWith {["", ""]};

(_points param [(GVAR(steerAt) getOrDefault [_thread, 0]) max 0, _points # 0]) params ["_name", "_pos"];
private _range = _vehicle distance2D _pos;
private _speed = vectorMagnitude velocity _vehicle;
private _way = format ["%1%2  %3",
    [round (_vehicle getDir _pos) mod DEG_FULL, DIGITS_BEARING] call CBA_fnc_formatNumber,
    toString [176],
    [SAY_DIST, _range] call EFUNC(flight,say)
];
if (_speed >= SPEED_MIN) then {
    private _seconds = round (_range / _speed);
    _way = format ["%1  %2:%3", _way, floor (_seconds / SECONDS_PER_MINUTE), [_seconds mod SECONDS_PER_MINUTE, DIGITS_TIME] call CBA_fnc_formatNumber];
};
[_name, _way]
