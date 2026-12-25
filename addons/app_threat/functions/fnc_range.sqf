#include "script_component.hpp"
/*
 * Author: YonV
 * How far out THREAT looks, as RANGE has it, in the player's flight units.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * 0: Metres <NUMBER>
 * 1: As the button says it <STRING>
 *
 * Example:
 * ([] call tacbft_app_threat_fnc_range) params ["_metres", "_word"]
 *
 * Public: No
 */

if (EGVAR(flight,units) isEqualTo UNITS_AVIATION) exitWith {
    private _miles = RANGES_NM select GVAR(rangeAt);
    [_miles * M_PER_NM, format ["%1 NM", _miles]]
};
private _km = RANGES_KM select GVAR(rangeAt);
[_km * M_PER_KM, format ["%1 KM", _km]]
