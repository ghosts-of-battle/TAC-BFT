#include "script_component.hpp"
/*
 * Author: YonV
 * What pressing a tile opens: its app - the MSG tile the reader, the LOG tile
 * the reader's LOG view (or, in MAP FIRST, the LOG pane: FUNC(appLog)). The
 * band (FUNC(panelTiles)) uses it. A tile with no app but with a page in
 * SETTINGS (BFT) opens that page.
 *
 * Arguments:
 * 0: App id <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["squad"] call tacbft_tacpad_apps_fnc_tileOpen
 *
 * Public: No
 */

params [["_app", "", [""]]];

if (_app isEqualTo "") exitWith {};
// The BFT tile is the map: whatever is open closes (user, 2026-12-24: "Have
// it go to the map screen"; it opened SETTINGS > BFT, which SETTINGS has).
if (_app isEqualTo BFT_TILE_APP) exitWith {[] call EFUNC(tacpad,appClose)};
// The MSG tile is the reader, not an app (user, 2026-10-24).
if (_app isEqualTo "msg") exitWith {[] call EFUNC(tacpad,openReader)};
// The LOG tile is the reader's LOG view (2026-11-09); a pane in MAP FIRST.
if (_app isEqualTo LOG_APP && {(uiNamespace getVariable [QEGVAR(tacpad,paneHandler), {}]) isEqualTo {}}) exitWith {[] call FUNC(openLog)};
if (!(_app in EGVAR(tacpad,appHandlers)) && {(GVAR(settingsSections) findIf {(_x # 0) isEqualTo _app}) >= 0}) exitWith {
    ["settings", [_app], true] call EFUNC(tacpad,openApp);
};
[_app, [], true] call EFUNC(tacpad,openApp);
