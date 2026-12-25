#include "script_component.hpp"
/*
 * Author: YonV
 * How an app opens in MAP FIRST (docs/new/PLAN_ATAK_STYLE.md step 13): a SIDE
 * pane beside the live map, a SMALL one no taller than the app asks for, or a
 * WIDE pane with a strip of map left of it. An
 * app's CfgTacbftApps class says it with pane = "side", "small" or "wide"; TAC-BFT's own
 * map apps are SIDE (PANE_SIDE_APPS); the rest are WIDE. An app whose tabs need
 * different panes says which in GVAR(paneKinds) as it draws (TAC//C2: the board
 * WIDE, its map tabs SIDE).
 *
 * Arguments:
 * 0: App id <STRING>
 *
 * Return Value:
 * PANE_SIDE, PANE_SMALL or PANE_WIDE, or what the app asked for <STRING>
 *
 * Example:
 * ["squad"] call tacbft_tacpad_fnc_appPane
 *
 * Public: Yes
 */

params [["_app", "", [""]]];

private _asked = GVAR(paneKinds) getOrDefault [_app, ""];
if (_asked isNotEqualTo "") exitWith {_asked};
private _config = (([true] call FUNC(appConfig)) select {(_x # 0) isEqualTo _app}) param [0, []];
private _pane = _config param [4, ""];
if (_pane in [PANE_SIDE, PANE_SMALL, PANE_WIDE]) exitWith {_pane};
[PANE_WIDE, PANE_SIDE] select (_app in PANE_SIDE_APPS)
