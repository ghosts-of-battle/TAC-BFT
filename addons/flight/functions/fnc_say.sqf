#include "script_component.hpp"
/*
 * Author: YonV
 * A height, a speed or a range in the player's flight units (GVAR(units)):
 * feet, knots and nautical miles, or metres, km/h and kilometres.
 *
 * Arguments:
 * 0: SAY_ALT, SAY_SPEED or SAY_DIST <STRING>
 * 1: Metres, or metres per second <NUMBER>
 *
 * Return Value:
 * Text, e.g. "1250 FT" <STRING>
 *
 * Example:
 * ["alt", 380] call tacbft_flight_fnc_say
 *
 * Public: Yes
 */

params [["_what", SAY_DIST, [""]], ["_value", 0, [0]]];

private _aviation = GVAR(units) isEqualTo UNITS_AVIATION;
switch (_what) do {
    case SAY_ALT: {
        if (_aviation) exitWith {format ["%1 FT", round (_value * FEET_PER_M / ROUND_FEET) * ROUND_FEET]};
        format ["%1 M", round (_value / ROUND_METRES) * ROUND_METRES]
    };
    case SAY_SPEED: {
        if (_aviation) exitWith {format ["%1 KT", round (_value * KT_PER_MS)]};
        format ["%1 KM/H", round (_value * KMH_PER_MS)]
    };
    default {
        if (_aviation) exitWith {format ["%1 NM", (_value / M_PER_NM) toFixed 1]};
        if (_value < M_PER_KM) exitWith {format ["%1 M", round _value]};
        format ["%1 KM", (_value / M_PER_KM) toFixed 1]
    };
}
