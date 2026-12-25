#include "script_component.hpp"
/*
 * Author: YonV
 * A report's age as the map writes it: "40s", "4m", "2h".
 *
 * Arguments:
 * 0: Age in seconds <NUMBER>
 *
 * Return Value:
 * Age label <STRING>
 *
 * Example:
 * [245] call tacbft_bft_fnc_ageText // "4m"
 *
 * Public: No
 */

params [["_age", 0, [0]]];

_age = floor (_age max 0);
if (_age < SECONDS_PER_MINUTE) exitWith {format ["%1s", _age]};
if (_age < SECONDS_PER_HOUR) exitWith {format ["%1m", floor (_age / SECONDS_PER_MINUTE)]};
format ["%1h", floor (_age / SECONDS_PER_HOUR)]
