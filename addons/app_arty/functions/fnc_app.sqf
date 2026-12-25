#include "script_component.hpp"
/*
 * Author: YonV
 * ARTY - the artillery team's app, two tabs (user, 2026-12-13: "combine arty
 * and arty tables into a single tabs app"):
 *
 *     CALCULATOR     the gun, the target and the firing solution (FUNC(appCalc))
 *     RANGE TABLES   the gun's table, charge by charge (FUNC(appTables)); only
 *                    with ACE's artillery tables, and without them no tab row
 *
 * The tabs stay put; the page under them scrolls. The calculator leaves the map
 * room for the gun-target line; the tables' columns take the WIDE pane.
 *
 * Arguments:
 * 0: Host display <DISPLAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["arty", [], true] call tacbft_tacpad_fnc_openApp
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]]];

if (isNull _display) exitWith {};
private _hasTables = !isNil "ace_artillerytables_fnc_calculateSolution";
private _tab = [TAB_CALC, uiNamespace getVariable [QGVAR(tab), TAB_CALC]] select _hasTables;

EGVAR(tacpad,paneKinds) set [APP_ID, [PANE_SIDE, PANE_WIDE] select (_tab isEqualTo TAB_TABLES)];
([_display, APP_TITLE, ARTY_APP_W, ARTY_APP_H] call EFUNC(tacpad,appFrame)) params ["", "_body"];
if (isNull _body) exitWith {};
(ctrlPosition _body) params ["", "", "_w", "_h"];

private _top = 0;
if (_hasTables) then {
    private _rowH = (ROW_H * EGVAR(tacpad,textScale) * EGVAR(tacpad,uiScale) * HOST_H) max ([TEXT_BODY] call EFUNC(tacpad,textH));
    [_body, [0, 0, _w, _rowH], APP_TABS, _tab, QGVAR(tab), APP_ID] call EFUNC(tacpad_apps,appPageTabs);
    _top = _rowH + PAD * HOST_H;
};

private _pane = _display ctrlCreate [QEGVAR(tacpad,body), -1, _body];
_pane ctrlSetPosition [0, _top, _w, _h - _top];
_pane ctrlCommit 0;
if (_tab isEqualTo TAB_TABLES) then {
    [_pane] call FUNC(appTables);
} else {
    [_pane] call FUNC(appCalc);
};
