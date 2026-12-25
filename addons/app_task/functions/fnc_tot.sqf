#include "script_component.hpp"
/*
 * Author: YonV
 * The time on target, counted down: HHMM or HHMMSS on the game's clock, or +n
 * minutes from when the tasking was sent.
 *
 * Arguments:
 * 0: The tasking's values (tacbft_flight_fnc_taskBody) <HASHMAP>
 * 1: The tasking message <HASHMAP>
 *
 * Return Value:
 * Text, e.g. "1430 - IN 04:12", "" for none <STRING>
 *
 * Example:
 * [_values, _tasking] call tacbft_app_task_fnc_tot
 *
 * Public: No
 */

params [["_values", createHashMap, [createHashMap]], ["_tasking", createHashMap, [createHashMap]]];

private _asked = _values getOrDefault [KEY_TOT, ""];
if !(_asked isEqualType "") then {_asked = str _asked};
_asked = trim _asked;
if (_asked isEqualTo "") exitWith {""};

private _digits = _asked regexReplace ["[^0-9]", ""];
private _at = -1;
if (_asked select [0, 1] isEqualTo "+") then {
    (_tasking getOrDefault ["gameTime", date]) params ["", "", "", "_hour", "_minute"];
    _at = _hour * SECONDS_PER_HOUR + (_minute + parseNumber _digits) * SECONDS_PER_MINUTE;
} else {
    if !(count _digits in [TOT_HHMM, TOT_HHMMSS]) exitWith {};
    _at = (parseNumber (_digits select [0, 2])) * SECONDS_PER_HOUR
        + (parseNumber (_digits select [2, 2])) * SECONDS_PER_MINUTE
        + parseNumber (_digits select [4, 2]);
};
// Words the clock cannot count are said as they are.
if (_at < 0) exitWith {_asked};

// The nearest such time, so one just past midnight is not a day away; and real
// seconds, where the mission's clock runs faster.
private _left = (_at - dayTime * SECONDS_PER_HOUR) mod SECONDS_PER_DAY;
if (_left < -SECONDS_PER_DAY / 2) then {_left = _left + SECONDS_PER_DAY};
if (_left > SECONDS_PER_DAY / 2) then {_left = _left - SECONDS_PER_DAY};
_left = round (_left / (timeMultiplier max TIME_MULTIPLIER_MIN));
private _seconds = abs _left;
format ["%1%2 - %3 %4:%5",
    [floor (_at / SECONDS_PER_HOUR) mod HOURS_PER_DAY, DIGITS_TIME] call CBA_fnc_formatNumber,
    [floor ((_at mod SECONDS_PER_HOUR) / SECONDS_PER_MINUTE), DIGITS_TIME] call CBA_fnc_formatNumber,
    ["IN", "LATE"] select (_left < 0),
    [floor (_seconds / SECONDS_PER_MINUTE), DIGITS_TIME] call CBA_fnc_formatNumber,
    [_seconds mod SECONDS_PER_MINUTE, DIGITS_TIME] call CBA_fnc_formatNumber
]
