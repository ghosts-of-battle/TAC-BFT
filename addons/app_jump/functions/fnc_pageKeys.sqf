#include "script_component.hpp"
/*
 * Author: YonV
 * The JUMP page's keys on the walking devices and the flight panels
 * (tacbft_devices_pageKeys; user, 2026-12-24: "make it a jump app"): UP RED
 * 60, again RED 30; DOWN GREEN. Only for a player who may work the light
 * (FUNC(allowed)).
 *
 * Arguments:
 * 0: Slot <NUMBER>
 *
 * Return Value:
 * [[key, hint word, code], ...] <ARRAY>
 *
 * Example:
 * [0] call tacbft_app_jump_fnc_pageKeys
 *
 * Public: No
 */

if !([] call FUNC(allowed)) exitWith {[]};
private _vehicle = objectParent (call CBA_fnc_currentUnit);
private _red60 = (_vehicle getVariable [QGVAR(light), LIGHT_OFF]) isEqualTo LIGHT_RED && {(_vehicle getVariable [QGVAR(seconds), 0]) isEqualTo (RED_SECONDS # 0)};
private _seconds = RED_SECONDS select ([0, 1] select _red60);
[
    ["UP", format [WORD_RED_KEY, _seconds], compile format ["['%1', %2] call %3", LIGHT_RED, _seconds, QFUNC(press)]],
    ["DOWN", WORD_GREEN_KEY, {[LIGHT_GREEN] call FUNC(press)}]
]
