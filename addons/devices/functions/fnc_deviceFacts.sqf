#include "script_component.hpp"
/*
 * Author: YonV
 * What every device's header bar says - the tablet's (FUNC(tabletBar)) and
 * the phone's and side devices' (FUNC(overlayDraw); user, 2026-10-21: "the
 * devices still need some kind of header bar with info"). One answer, so the
 * bars cannot disagree:
 *
 *   clock     mission time (tacbft_tacpad_fnc_clock)
 *   dtg       the date-time group, DDHHMMZ MON YY
 *   heading   where the man or his vehicle points, three figures
 *   grid      the grid, 8 or 10 figures (FUNC(overlayGrid))
 *   who       "NAME . GROUP"
 *   channels  the custom-channel gauge, "" for none (FUNC(channelText))
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Facts <HASHMAP>
 *
 * Example:
 * private _facts = [] call tacbft_devices_fnc_deviceFacts
 *
 * Public: No
 */

private _unit = call CBA_fnc_currentUnit;
private _grid = [] call FUNC(overlayGrid);

// DTG: DDHHMMZ MON YY, mission time being Zulu (as TAC//MSG writes it).
date params ["_year", "_month", "_day", "_hour", "_minute"];
private _fnc_two = {[_this, DTG_DIGITS] call CBA_fnc_formatNumber};
private _dtg = format ["%1%2%3Z %4 %5", _day call _fnc_two, _hour call _fnc_two, _minute call _fnc_two, MONTHS select (_month - 1), (_year % CENTURY) call _fnc_two];

createHashMapFromArray [
    ["clock", [CBA_missionTime] call EFUNC(tacpad,clock)],
    ["dtg", _dtg],
    ["heading", [round (getDir vehicle _unit) % DEGREES_PER_CIRCLE, BEARING_DIGITS] call CBA_fnc_formatNumber],
    ["grid", _grid],
    ["who", format ["%1 %2 %3", toUpper name _unit, MIDDOT, toUpper groupId group _unit]],
    ["channels", [] call FUNC(channelText)],
    // Point Man's next waypoint while a route is walked, "" otherwise.
    ["nav", if (isNil QEFUNC(pointman,navText)) then {""} else {[] call OPTFUNC(pointman,navText)}],
    // The battery of the device in use (tacbft_power_fnc_level), "" with
    // batteries off (user, 2026-10-30: "the battery % on the tablet ... needs
    // to work"; 2026-12-24: the charging pack).
    ["batt", if (isNil QEFUNC(power,level)) then {""} else {
        private _level = [] call OPTFUNC(power,level);
        if (_level < 0) then {""} else {format ["BATT %1%2", round (_level * PERCENT), "%"]}
    }]
]
