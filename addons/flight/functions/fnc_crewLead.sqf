#include "script_component.hpp"
/*
 * Author: YonV
 * The one who reports for an aircraft: its pilot when that is a player, else the
 * first player in its crew. Every machine answers the same.
 *
 * Arguments:
 * 0: Aircraft <OBJECT>
 *
 * Return Value:
 * The player, objNull for an aircraft with none <OBJECT>
 *
 * Example:
 * [_vehicle] call tacbft_flight_fnc_crewLead
 *
 * Public: Yes
 */

params [["_vehicle", objNull, [objNull]]];
if (isNull _vehicle) exitWith {objNull};

private _pilot = currentPilot _vehicle;
if (isPlayer _pilot && {alive _pilot}) exitWith {_pilot};

private _crew = (fullCrew [_vehicle, "", false]) select {
    _x params ["_unit", "_role", "", "", "_passenger"];
    !_passenger && {toLowerANSI _role isNotEqualTo SEAT_CARGO} && {isPlayer _unit} && {alive _unit}
};
(_crew param [0, []]) param [0, objNull]
