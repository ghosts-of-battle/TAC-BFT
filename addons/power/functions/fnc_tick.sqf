#include "script_component.hpp"
/*
 * Author: YonV
 * The drain, every DRAIN_TICK seconds: each device whose screen is up
 * (FUNC(inUse)) loses the mission time gone since the last tick over Battery
 * time. One notice as it goes low, one as it goes flat; flat, its screen goes
 * down (FUNC(switchOff)). Mission time, so a paused game does not drain.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_power_fnc_tick
 *
 * Public: No
 */

private _now = CBA_missionTime;
private _gone = _now - GVAR(tickLast);
GVAR(tickLast) = _now;

if (GVAR(batteryTime) <= 0 || _gone <= 0 || isNull player) exitWith {};
// IN A VEHICLE THE DEVICES CHARGE OFF IT (user, 2026-12-24: "It charges off
// the vehicle, so just put it always at like 100"): full, no drain.
if (!isNull objectParent player) exitWith {
    {[_x, LEVEL_FULL] call FUNC(setLevel)} forEach ([] call FUNC(carried));
};
private _drop = _gone / (GVAR(batteryTime) * SECONDS_PER_MINUTE);

{
    private _old = [_x] call FUNC(level);
    private _new = (_old - _drop) max LEVEL_FLAT;
    [_x, _new] call FUNC(setLevel);
    if (_old > LEVEL_LOW && _new <= LEVEL_LOW && _new > LEVEL_FLAT) then {
        [NOTE_TITLE, format [NOTE_LOW, [_x] call FUNC(name), round (_new * PERCENT), "%"]] call EFUNC(notify,notify);
    };
    if (_old > LEVEL_FLAT && _new <= LEVEL_FLAT) then {
        [_x, true] call FUNC(flat);
        [_x] call FUNC(switchOff);
    };
} forEach ([] call FUNC(inUse));
