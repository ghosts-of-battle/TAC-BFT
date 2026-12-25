#include "script_component.hpp"
/*
 * Author: YonV
 * The ARTY tile, the artillery team's own - the provider
 * tacbft_tacpad_apps_fnc_tileData asks (tacbft_tacpad_apps_tileProviders,
 * registered in XEH_preInit). Moved out of tileData unchanged (DESIGN_OS.md
 * 7.4 step 11): the same id, words and states.
 *
 * Only on an artillery team - a squad whose ORBAT kind is art or mortar
 * (tacbft_common_fnc_artyGroups; user, 2026-10-25). The counter-battery
 * radar's last fix, hot for ARTY_FIX_HOT seconds; the gun he is at. Pressing
 * it opens the calculator.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Tile entries, [] or one [appId, kicker, qualifier, value, detail, state] <ARRAY>
 *
 * Example:
 * [] call tacbft_app_arty_fnc_tile
 *
 * Public: No
 */

if (isNil QEFUNC(common,artyGroups) || {!((group player) in ([side group player] call EFUNC(common,artyGroups)))}) exitWith {[]};

private _gun = [] call FUNC(gun);
private _gunWord = ["NO GUN", "GUN UP"] select (!isNull _gun);
if (GVAR(artyFix) isEqualTo []) exitWith {
    // A gun to fire is "ok" - the green outline (user, 2026-10-30, the mockup).
    [[APP_ID, "ARTY", _gunWord, "--", "NO RADAR FIX", ["rest", "ok"] select (!isNull _gun)]]
};

GVAR(artyFix) params ["_fixPos", "_fixAt"];
private _age = CBA_missionTime - _fixAt;
// The fix at the player's grid digits, as the device header draws
// them (tacbft_devices_gridDigits; review 2026-11-01, item 2.7).
private _fixGrid = if (isNil QEFUNC(devices,overlayGrid)) then {
    mapGridPosition _fixPos
} else {
    [_fixPos] call EFUNC(devices,overlayGrid)
};
[[
    APP_ID, "ARTY", _gunWord, _fixGrid,
    format ["RADAR FIX %1 MIN AGO - PRESS TO PLOT", floor (_age / 60)],
    ["rest", "alert"] select (_age < ARTY_FIX_HOT)
]]
