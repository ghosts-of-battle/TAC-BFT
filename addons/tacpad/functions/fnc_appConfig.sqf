#include "script_component.hpp"
/*
 * Author: YonV
 * The apps declared in CfgTacbftApps by any mod (CfgTacbftApps.hpp), sorted
 * by id: what the tablet's MENU, the device app keys and the key hints offer
 * besides TAC-BFT's built-in list. Config, so it is there in preInit, before
 * any CBA setting is declared. Read once and kept (config does not change).
 *
 * Arguments:
 * 0: With the ones this player may not open now <BOOL> (optional, default false):
 *    a key keeps an app that is only there in a vehicle
 *
 * Return Value:
 * [[id, display name, in MENU, on the app keys, pane ("side", "wide" or "")], ...] <ARRAY>
 *
 * Example:
 * [] call tacbft_tacpad_fnc_appConfig
 *
 * Public: Yes
 */

params [["_every", false, [false]]];

if (!isNil QGVAR(appConfigCache)) exitWith {GVAR(appConfigCache) select {_every || {[_x # 0] call FUNC(appAllowed)}}};

private _out = ("true" configClasses (configFile >> CFG_APPS)) apply {
    [
        configName _x,
        [getText (_x >> "displayName"), toUpper configName _x] select (getText (_x >> "displayName") isEqualTo ""),
        getNumber (_x >> "menu") > 0,
        getNumber (_x >> "key") > 0,
        toLowerANSI getText (_x >> "pane")
    ]
};
_out sort true;
GVAR(appConfigCache) = _out;
_out select {_every || {[_x # 0] call FUNC(appAllowed)}}
