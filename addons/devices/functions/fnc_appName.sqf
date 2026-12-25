#include "script_component.hpp"
/*
 * Author: YonV
 * An app's short name for the key hints and MAP FIRST's stops strip: the
 * devices' own (HINT_APP_NAMES), else what another mod's CfgTacbftApps entry
 * says, else the id in capitals.
 *
 * Arguments:
 * 0: App id <STRING>
 *
 * Return Value:
 * Name <STRING>
 *
 * Example:
 * ["squad"] call tacbft_devices_fnc_appName
 *
 * Public: No
 */

params [["_app", "", [""]]];

private _own = (createHashMapFromArray HINT_APP_NAMES) getOrDefault [_app, ""];
if (_own isNotEqualTo "") exitWith {_own};
private _config = (([true] call EFUNC(tacpad,appConfig)) select {(_x # 0) isEqualTo _app}) param [0, []];
if (_config isNotEqualTo []) exitWith {toUpper (_config # 1)};
toUpper _app
