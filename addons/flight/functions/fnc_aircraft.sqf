#include "script_component.hpp"
/*
 * Author: YonV
 * The aircraft the player crews: pilot, copilot, gunner or crew chief. A
 * passenger has none, and a parachute is no aircraft.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * The aircraft, objNull for none <OBJECT>
 *
 * Example:
 * private _vehicle = [] call tacbft_flight_fnc_aircraft
 *
 * Public: Yes
 */

if (!hasInterface || {isNull player}) exitWith {objNull};
private _vehicle = objectParent player;
if (isNull _vehicle || {!(_vehicle isKindOf KIND_AIRCRAFT)} || {_vehicle isKindOf KIND_PARACHUTE}) exitWith {objNull};

private _seats = fullCrew [_vehicle, "", false];
private _seat = _seats param [_seats findIf {(_x # 0) isEqualTo player}, []];
_seat params ["", ["_role", SEAT_CARGO], "", "", ["_passenger", false]];
[_vehicle, objNull] select (_passenger || toLowerANSI _role isEqualTo SEAT_CARGO)
