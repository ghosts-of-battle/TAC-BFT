#include "script_component.hpp"
/*
 * Author: YonV
 * What an aircraft is doing. With a player in the crew it is what his machine
 * keeps (FUNC(tick)); without one, on the ground or not.
 *
 * Arguments:
 * 0: Aircraft <OBJECT>
 *
 * Return Value:
 * STATUS_GROUND, STATUS_ROUTE, STATUS_STATION or STATUS_RTB <STRING>
 *
 * Example:
 * [_vehicle] call tacbft_flight_fnc_status
 *
 * Public: Yes
 */

params [["_vehicle", objNull, [objNull]]];

private _kept = _vehicle getVariable [QGVAR(status), ""];
if (_kept isNotEqualTo "" && {!isNull ([_vehicle] call FUNC(crewLead))}) exitWith {_kept};
[STATUS_ROUTE, STATUS_GROUND] select (isTouchingGround _vehicle)
