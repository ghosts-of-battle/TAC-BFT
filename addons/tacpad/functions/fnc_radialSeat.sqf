#include "script_component.hpp"
/*
 * Author: YonV
 * Where the player is, for the radial menu by situation (user, 2026-12-24:
 * "a pilot should get something different than a person driving a vehicle.
 * And an infantry person should get something different"): crew of an
 * aircraft, crew of any other vehicle, or on foot. A passenger, a gunner from
 * a cargo seat (a person turret) included, counts as on foot.
 *
 * Arguments:
 * 0: Unit <OBJECT> (optional, default the player's current unit)
 *
 * Return Value:
 * RADIAL_SEAT_AIR, RADIAL_SEAT_CREW or RADIAL_SEAT_FOOT <STRING>
 *
 * Example:
 * [] call tacbft_tacpad_fnc_radialSeat
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]]];

if (isNull _unit) then {_unit = call CBA_fnc_currentUnit};
private _vehicle = objectParent _unit;
if (isNull _vehicle) exitWith {RADIAL_SEAT_FOOT};
((fullCrew _vehicle) select {(_x # 0) isEqualTo _unit}) param [0, []] params ["", ["_role", "cargo"], "", "", ["_personTurret", false]];
if (_role isEqualTo "cargo" || _personTurret) exitWith {RADIAL_SEAT_FOOT};
[RADIAL_SEAT_CREW, RADIAL_SEAT_AIR] select (_vehicle isKindOf "Air")
