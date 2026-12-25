#include "script_component.hpp"
/*
 * Author: YonV
 * How many passenger seats a vehicle has, empty ones included: cargo seats and
 * seats to fire from (person turrets) - never the driver, commander, gunner or
 * any other crew turret (user, 2026-12-24: "counting passenger seats, not
 * driver and commander seats"). ALL IN? is for a vehicle with more than
 * ALL_IN_SEATS_OVER of them (FUNC(allInRadial), FUNC(srvAllIn)).
 *
 * Arguments:
 * 0: Vehicle <OBJECT>
 *
 * Return Value:
 * Passenger seats <NUMBER>
 *
 * Example:
 * [vehicle player] call tacbft_tacpad_fnc_allInSeats
 *
 * Public: No
 */

params [["_vehicle", objNull, [objNull]]];

if (isNull _vehicle) exitWith {0};
(count (fullCrew [_vehicle, "cargo", true])) + (count ((fullCrew [_vehicle, "turret", true]) select {_x param [4, false]}))
