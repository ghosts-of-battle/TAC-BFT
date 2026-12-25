#include "script_component.hpp"
/*
 * Author: YonV
 * A device's battery, 0 (flat) to 1 (full). The indicators read it: the
 * devices' BATT cell and header bar, and the ATAK screen.
 *
 * With no class: the device whose screen is up now (FUNC(inUse); the lowest
 * if two are). -1 when Battery time is 0 (batteries off), for a class with no
 * battery, or with no class and no device up (the vehicle tablet, an
 * aircraft's crew).
 *
 * Arguments:
 * 0: Device item class, e.g. "tacbft_devices_phone"; "" for the one in use <STRING> (optional, default "")
 *
 * Return Value:
 * Level 0..1, or -1 <NUMBER>
 *
 * Example:
 * [] call tacbft_power_fnc_level
 * ["tacbft_atak_s20"] call tacbft_power_fnc_level
 *
 * Public: Yes
 */

params [["_class", "", [""]]];

if (GVAR(batteryTime) <= 0 || {isNull player}) exitWith {LEVEL_NONE};

if (_class isEqualTo "") exitWith {
    // No screen counted up (an app over it; user, 2026-12-24: "Battery
    // percentage also disappears when another app screens"): the carried ones.
    private _using = [] call FUNC(inUse);
    if (_using isEqualTo []) then {_using = ([] call FUNC(carried)) select {_x in GVAR(classes)}};
    if (_using isEqualTo []) exitWith {LEVEL_NONE};
    selectMin (_using apply {player getVariable [LEVEL_VAR(_x), LEVEL_FULL]})
};

if !(_class in GVAR(classes)) exitWith {LEVEL_NONE};
player getVariable [LEVEL_VAR(_class), LEVEL_FULL]
