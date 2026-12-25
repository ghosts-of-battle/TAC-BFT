#include "script_component.hpp"
/*
 * Author: YonV
 * The left pane (user, 2026-12-20: "on the left all player menu, with tabs
 * for vechicles ect"): everything you can pick, on tabs - PLAYERS, VEHICLES,
 * AI, MARKERS - with a filter over the list and the count under it. The map
 * shows what the open tab lists.
 *
 * Arguments:
 * 0: The pane <CONTROL>
 * 1: Row height <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_pane, _rowH] call tacbft_app_adminpanel_fnc_left
 *
 * Public: No
 */

params [["_pane", controlNull, [controlNull]], ["_rowH", 0, [0]]];

(ctrlPosition _pane) params ["", "", "_w", "_h"];
private _pad = PAD * HOST_W;
private _gy = PAD * HOST_H;
private _tab = uiNamespace getVariable [QGVAR(leftTab), "players"];

[_pane, [_pad, _gy, _w - 2 * _pad, _rowH], TABS_LEFT, _tab, QGVAR(leftTab), APP_ID] call EFUNC(tacpad_apps,appPageTabs);
private _top = 2 * _gy + _rowH;

private _box = (ctrlParent _pane) ctrlCreate [QEGVAR(tacpad,input), -1, _pane];
_box ctrlSetPosition [_pad, _top, _w - 2 * _pad, _rowH];
_box ctrlSetFontHeight ([] call EFUNC(tacpad,fontH));
_box ctrlSetTextColor (["ink"] call EFUNC(tacpad,theme));
_box ctrlSetText GVAR(filter);
_box ctrlSetTooltip "FILTER";
_box ctrlCommit 0;
[_pane, [_pad, _top, _w - 2 * _pad, _rowH], ["line"] call EFUNC(tacpad,theme), RULE_THIN] call EFUNC(tacpad,drawFrame);
_box ctrlAddEventHandler ["KeyUp", {
    params ["_box"];
    GVAR(filter) = ctrlText _box;
    [uiNamespace getVariable [QGVAR(list), controlNull], uiNamespace getVariable [QGVAR(listRowH), 0]] call FUNC(list);
}];
_top = _top + _rowH + _gy;

private _footY = _h - _gy - _rowH;
private _list = [_pane, [_pad, _top, _w - 2 * _pad, _footY - _gy - _top]] call FUNC(body);
uiNamespace setVariable [QGVAR(list), _list];
uiNamespace setVariable [QGVAR(listRowH), _rowH];
private _foot = [_list, _rowH] call FUNC(list);
[_pane, [_pad, _footY, _w - 2 * _pad, _rowH], _foot, ["dim"] call EFUNC(tacpad,theme), TEXT_LABEL, false, "left", false, FONT_MONO] call EFUNC(tacpad,drawText);
