#include "script_component.hpp"
/*
 * Author: YonV
 * The colour an aircraft's fuel is said in: green, amber from its JOKER, red from
 * its BINGO.
 *
 * Arguments:
 * 0: Aircraft <OBJECT>
 *
 * Return Value:
 * RGBA <ARRAY>
 *
 * Example:
 * [_vehicle] call tacbft_flight_fnc_fuelColour
 *
 * Public: Yes
 */

params [["_vehicle", objNull, [objNull]]];

([_vehicle] call FUNC(limits)) params ["_joker", "_bingo"];
private _fuel = fuel _vehicle;
switch (true) do {
    case (_fuel <= _bingo): {FLIGHT_RED};
    case (_fuel <= _joker): {FLIGHT_AMBER};
    default {FLIGHT_GREEN};
}
