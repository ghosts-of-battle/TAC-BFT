#include "script_component.hpp"
/*
 * Author: YonV
 * The radial menu's ALL IN? for a vehicle's crew (user, 2026-12-24: "when
 * boarding an aircraft, everybody should get that all in yes no question";
 * "the all in also needs to be for APCs"; any vehicle with more than three
 * passenger seats). Offered to crew of such a vehicle - aircraft, APC, truck -
 * and pressable while a player rides in a passenger seat (FUNC(allInAsk)).
 *
 * Arguments:
 * 0: Context, from FUNC(radialContext) <HASHMAP>
 *
 * Return Value:
 * Items [label, code, enabled, danger] <ARRAY>
 *
 * Example:
 * [_context] call tacbft_tacpad_fnc_allInRadial
 *
 * Public: No
 */

private _unit = call CBA_fnc_currentUnit;
private _vehicle = objectParent _unit;
if (isNull _vehicle || {([_unit] call FUNC(radialSeat)) isEqualTo RADIAL_SEAT_FOOT}) exitWith {[]};
if (([_vehicle] call FUNC(allInSeats)) <= ALL_IN_SEATS_OVER) exitWith {[]};
private _aboard = (crew _vehicle) findIf {isPlayer _x && {([_x] call FUNC(radialSeat)) isEqualTo RADIAL_SEAT_FOOT}} >= 0;
[[ALL_IN_WORD, {[] call FUNC(allInAsk)}, _aboard, false]]
