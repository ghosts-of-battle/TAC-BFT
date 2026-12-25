#include "script_component.hpp"
/*
 * Author: YonV
 * Arms an alarm that many seconds from now. The player's own, kept on this
 * machine (user, 2026-12-07: "it should be stand alone" - it was the hacking
 * addon's server roster). It rings through FUNC(alarmRing) when it comes due,
 * unless it was deleted first (FUNC(alarmDelete)).
 *
 * Arguments:
 * 0: Delay in seconds <NUMBER>
 *
 * Return Value:
 * Armed <BOOL>
 *
 * Example:
 * [900] call tacbft_app_timer_fnc_alarmAdd
 *
 * Public: No
 */

params [["_delay", 0, [0]]];

if (!hasInterface || _delay <= 0 || {count GVAR(alarms) >= ALARM_MAX_ARMED}) exitWith {false};

private _id = GVAR(alarmNextId);
GVAR(alarmNextId) = _id + 1;
private _at = CBA_missionTime + (_delay min ALARM_MAX_DELAY);
GVAR(alarms) pushBack [_id, _at, name player];

[{
    params ["_id", "_at"];
    CBA_missionTime >= _at || {(GVAR(alarms) findIf {(_x select 0) isEqualTo _id}) < 0}
}, {
    params ["_id"];
    private _i = GVAR(alarms) findIf {(_x select 0) isEqualTo _id};
    if (_i < 0) exitWith {};
    GVAR(alarms) deleteAt _i;
    [] call FUNC(alarmRing);
}, [_id, _at]] call CBA_fnc_waitUntilAndExecute;

true
