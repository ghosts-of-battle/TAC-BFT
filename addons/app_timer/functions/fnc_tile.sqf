#include "script_component.hpp"
/*
 * Author: YonV
 * The TIMER tile, the alarms and the stopwatch - the provider
 * tacbft_tacpad_apps_fnc_tileData asks (tacbft_tacpad_apps_tileProviders,
 * registered in XEH_preInit). Moved out of tileData unchanged (DESIGN_OS.md
 * 7.4 step 11): the same id, words and states.
 *
 * THE SOONEST ALARM WINS THE TILE. An armed alarm is a thing that will happen
 * to you; a stopwatch is a thing you are doing. If any alarm is armed the band
 * counts the nearest one down, and the stopwatch has the tile the rest of the
 * time - both read off the same places the screen reads.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Tile entries, one [appId, kicker, qualifier, value, detail, state] <ARRAY>
 *
 * Example:
 * [] call tacbft_app_timer_fnc_tile
 *
 * Public: No
 */

private _alarmList = GVAR(alarms);
private _soonest = -1;
private _soonestN = 0;
{
    private _left = (_x select 1) - CBA_missionTime;
    if (_soonest < 0 || _left < _soonest) then {
        _soonest = _left;
        _soonestN = _forEachIndex + 1;
    };
} forEach _alarmList;

([] call FUNC(state)) params ["_tSecs", "_tRunning", "_tDown", "_tExpired"];

if (_soonest >= 0) then {
    _tSecs = _soonest max 0;
    _tRunning = true;
    _tDown = true;
    _tExpired = false;
};

private _tHH = floor (_tSecs / 3600);
private _tClock = if (_tHH > 0) then {
    format ["%1:%2", _tHH, [floor ((_tSecs % 3600) / 60), 2] call CBA_fnc_formatNumber]
} else {
    format ["%1:%2", [floor (_tSecs / 60), 2] call CBA_fnc_formatNumber, [floor (_tSecs % 60), 2] call CBA_fnc_formatNumber]
};

// The qualifier is the alarm's number while one is armed (notes, 2026-10-30).
[[
    APP_ID,
    "TIMER",
    ["UP", ["DOWN", format ["#%1", _soonestN]] select (_soonest >= 0)] select _tDown,
    _tClock,
    switch (true) do {
        case (_soonest >= 0): {format ["%1 ARMED - SOONEST", count _alarmList]};
        case (_tExpired): {"TIME - PRESS TO RESET"};
        case (_tRunning): {"RUNNING"};
        case (_tSecs > 0): {"HELD"};
        default {"READY - PRESS TO SET"};
    },
    switch (true) do {
        case (_tExpired): {"alert"};
        case (_tDown && _tRunning && _tSecs <= 60): {"warn"};
        case (_tRunning): {"warn"};
        default {"rest"};
    }
]]
