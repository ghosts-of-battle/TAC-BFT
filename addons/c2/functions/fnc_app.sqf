#include "script_component.hpp"
/*
 * Author: YonV
 * TAC//C2, the leader's board for running the plan (TAC-BFT
 * docs/DESIGN_C2_APP.md). Three tabs:
 *
 *     BOARD         8 columns by 12 squads: who has reached which measure
 *                   (FUNC(appBoard)). Full-size devices only.
 *     MAP AND DRAW  draw a measure: type, ROUTE on the map, name, save
 *                   (FUNC(appDraw)).
 *     LIST          the side's measures, with DELETE (FUNC(appList)).
 *
 * On a list host (HOST_LIST, the ATAK's pane) every tab is a single column of
 * full-width rows in a scrolling body, and the board is a list of squads and
 * what each tracks (FUNC(appBoardList)).
 *
 * The board redraws when the published board changes, and every
 * GVAR(distanceTick) seconds for the distances, while the screen is idle.
 *
 * Arguments (app handler):
 * 0: Map display <DISPLAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["c2", [], true] call tacbft_tacpad_fnc_openApp
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]]];

if (isNull _display) exitWith {};
// The board is the full-size device's; on the vanilla map there is no device.
private _device = missionNamespace getVariable [QEGVAR(devices,device), ""];
private _full = _device isEqualTo "" || {isNil QEFUNC(devices,deviceClass)} || {([_device] call OPTFUNC(devices,deviceClass)) isEqualTo BOARD_DEVICE_CLASS};
private _tabs = [APP_TABS select {(_x # 0) isNotEqualTo TAB_BOARD}, APP_TABS] select _full;
private _tab = uiNamespace getVariable [QGVAR(tab), TAB_BOARD];
if ((_tabs findIf {(_x # 0) isEqualTo _tab}) < 0) then {_tab = (_tabs # 0) # 0};
// The board's menu and typed override belong to the board.
if (_tab isNotEqualTo TAB_BOARD) then {
    GVAR(menu) = [];
    GVAR(overrideFor) = "";
};

// The board's nine columns want the WIDE pane; the other tabs leave the map room
// to draw on (user, 2026-12-13: "wraped text hidden").
EGVAR(tacpad,paneKinds) set [APP_ID, [PANE_SIDE, PANE_WIDE] select (_tab isEqualTo TAB_BOARD)];
// ON A LIST HOST (HOST_LIST, the ATAK): the body scrolls, the tabs' words are
// short, the rows are the list's and the board is a list (FUNC(appBoardList)).
private _list = HOST_LIST;
([_display, "TAC//C2", APP_W, APP_H, _list] call EFUNC(tacpad,appFrame)) params ["", "_body"];
if (isNull _body) exitWith {};

private _rowH = (ROW_H * EGVAR(tacpad,textScale) * EGVAR(tacpad,uiScale) * HOST_H) max ([TEXT_BODY] call EFUNC(tacpad,textH));
(ctrlPosition _body) params ["", "", "_w", "_h"];
private _padY = PAD * HOST_H;
if (_list) then {
    _rowH = LIST_ROW_ONE;
    _padY = LIST_GAP_Y;
    _w = _w - ([] call EFUNC(tacpad,scrollW));
    _tabs = _tabs apply {
        private _id = _x # 0;
        (APP_TABS_LIST select {(_x # 0) isEqualTo _id}) param [0, _x]
    };
};

[_body, [0, 0, _w, _rowH], _tabs, _tab, QGVAR(tab), APP_ID] call EFUNC(tacpad_apps,appPageTabs);
private _area = [0, _rowH + _padY, _w, _h - _rowH - _padY];

// THE VIEW (user, 2026-12-24: "platoon view, squad view"), under the tabs on
// the board and the list; not while another addon forces one (FUNC(viewNow)).
if (_tab in [TAB_BOARD, TAB_LIST] && {(missionNamespace getVariable [QGVAR(viewForced), ""]) isEqualTo ""}) then {
    private _view = [] call FUNC(viewNow);
    private _padX = PAD * HOST_W;
    private _cellW = (_w - 2 * _padX) / count VIEWS;
    {
        _x params ["_id", "_label"];
        [_body, [_padX + _forEachIndex * _cellW, _area # 1, _cellW - _padX, _rowH * FILTER_ROW_K], _label, ["line", "fill"] select (_id isEqualTo _view), {
            params ["_ctrl"];
            profileNamespace setVariable [QGVAR(view), _ctrl getVariable [QEGVAR(tacpad_apps,pageData), VIEW_PLATOON]];
            [APP_ID, [], true] call EFUNC(tacpad,openApp);
        }, _id] call EFUNC(tacpad_apps,appPageButton);
    } forEach VIEWS;
    _area = [0, (_area # 1) + _rowH + _padY, _w, (_area # 3) - _rowH - _padY];
};

switch (_tab) do {
    case TAB_DRAW: {[_body, _area] call FUNC(appDraw)};
    case TAB_LIST: {[_body, _area] call FUNC(appList)};
    default {[_body, _area] call ([FUNC(appBoard), FUNC(appBoardList)] select _list)};
};

// The refresh: one loop for the app's life.
private _existing = uiNamespace getVariable [QGVAR(appPFH), -1];
if (_existing >= 0) then {
    [_existing] call CBA_fnc_removePerFrameHandler;
};
uiNamespace setVariable [QGVAR(appPFH), [{
    params ["", "_handle"];

    if !([APP_ID] call EFUNC(tacpad,appAlive)) exitWith {
        [_handle] call CBA_fnc_removePerFrameHandler;
        uiNamespace setVariable [QGVAR(appPFH), -1];
    };
    // A menu or a half-typed override stays as it is until the man acts.
    if (GVAR(menu) isNotEqualTo [] || GVAR(overrideFor) isNotEqualTo "") exitWith {};
    if ((uiNamespace getVariable [QGVAR(tab), TAB_BOARD]) isNotEqualTo TAB_BOARD) exitWith {};
    GVAR(boardSeen) params ["_seen", "_at"];
    private _raw = missionNamespace getVariable [format ["%1_%2", QGVAR(board), [side group player] call EFUNC(common,sideToText)], []];
    if (_raw isEqualTo _seen && {(CBA_missionTime - _at) < GVAR(distanceTick)}) exitWith {};
    if !([] call EFUNC(tacpad,appIdle)) exitWith {};
    [APP_ID] call EFUNC(tacpad,openApp);
}, APP_REFRESH, []] call CBA_fnc_addPerFrameHandler];
