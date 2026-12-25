#include "script_component.hpp"
/*
 * Author: YonV
 * An aircraft's time on station, said: how long it has been there, and how long
 * is left when its tasking asked for a number of minutes.
 *
 * Arguments:
 * 0: Aircraft <OBJECT>
 *
 * Return Value:
 * Text, "" when it is not on station <STRING>
 *
 * Example:
 * [_vehicle] call tacbft_flight_fnc_station
 *
 * Public: Yes
 */

params [["_vehicle", objNull, [objNull]]];

(_vehicle getVariable [QGVAR(station), []]) params [["_since", -1, [0]], ["_minutes", 0, [0]]];
if (_since < 0) exitWith {""};
private _been = floor ((CBA_missionTime - _since) / SECONDS_PER_MINUTE);
if (_minutes <= 0) exitWith {format ["%1 MIN", _been]};
format ["%1 MIN, %2 LEFT", _been, (_minutes - _been) max 0]
