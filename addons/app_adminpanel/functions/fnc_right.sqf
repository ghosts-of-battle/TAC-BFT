#include "script_component.hpp"
/*
 * Author: YonV
 * The right pane (user, 2026-12-20: "tabs on the right sorted by what your
 * doing"). With a top bar page open, that page and BACK. Otherwise the man you
 * picked, and his tabs: ACTIONS, FIND, MEDICAL, VEHICLE, then any a mod adds
 * (CFG_ADMIN_TABS; TAC//UNIT's QUALS).
 *
 * Arguments:
 * 0: The pane <CONTROL>
 * 1: Row height <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_pane, _rowH] call tacbft_app_adminpanel_fnc_right
 *
 * Public: No
 */

params [["_pane", controlNull, [controlNull]], ["_rowH", 0, [0]]];

(ctrlPosition _pane) params ["", "", "_w", "_h"];
private _pad = PAD * HOST_W;
private _gy = PAD * HOST_H;
private _ink = ["ink"] call EFUNC(tacpad,theme);
private _dim = ["dim"] call EFUNC(tacpad,theme);
private _top = _gy;
private _iw = _w - 2 * _pad;

private _page = uiNamespace getVariable [QGVAR(page), ""];
if (_page isNotEqualTo "") exitWith {
    private _title = ((TOP_PAGES select {(_x # 0) isEqualTo _page}) param [0, ["", ""]]) # 1;
    [_pane, [_pad, _top, _iw * 0.7, _rowH], _title, _ink, TEXT_TITLE, true] call EFUNC(tacpad,drawText);
    [_pane, [_pad + _iw * 0.7, _top, _iw * 0.3, _rowH], "BACK", {
        uiNamespace setVariable [QGVAR(page), ""];
        [] call FUNC(redraw);
    }] call FUNC(button);
    _top = _top + _rowH + 2 * _gy;
    private _body = [_pane, [_pad, _top, _iw, _h - _top - _gy]] call FUNC(body);
    private _bw = _iw - ([] call EFUNC(tacpad,scrollW));
    switch (_page) do {
        case "world": {[_body, _bw, _rowH] call FUNC(pageWorld)};
        case "mission": {[_body, _bw, _rowH] call FUNC(pageMission)};
        case "messages": {[_body, _bw, _rowH, true] call FUNC(messages)};
        default {[_body, _bw, _rowH] call FUNC(pageServer)};
    };
};

private _target = GVAR(target);
if (isNull _target) exitWith {
    [_pane, [_pad, _top, _iw, _rowH * 2], "PICK ONE ON THE LEFT OR ON THE MAP.", _dim, TEXT_BODY] call EFUNC(tacpad,drawText);
};

private _man = [_target] call FUNC(man);
private _title = if (_target isKindOf "CAManBase") then {
    format ["%1 · %2", toUpper name _target, toUpper groupId group _target]
} else {
    toUpper getText (configOf _target >> "displayName")
};
[_pane, [_pad, _top, _iw, _rowH], _title, _ink, TEXT_TITLE, true] call EFUNC(tacpad,drawText);
_top = _top + _rowH + _gy;

// The tabs, TABS_PER_ROW a row so every word keeps the one text size. A mod's
// tab is [id, label, function]: its class name, label and function.
private _tab = uiNamespace getVariable [QGVAR(rightTab), "actions"];
private _added = ("isText (_x >> 'function')" configClasses (configFile >> CFG_ADMIN_TABS)) apply {
    [configName _x, toUpper getText (_x >> "label"), getText (_x >> "function")]
};
private _tabs = TABS_RIGHT + (_added apply {[_x # 0, _x # 1]});
for "_at" from 0 to (count _tabs - 1) step TABS_PER_ROW do {
    private _row = _tabs select [_at, TABS_PER_ROW];
    [_pane, [_pad, _top, _iw * (count _row) / TABS_PER_ROW, _rowH], _row, _tab, QGVAR(rightTab), APP_ID] call EFUNC(tacpad_apps,appPageTabs);
    _top = _top + _rowH + _gy;
};
_top = _top + _gy;

private _body = [_pane, [_pad, _top, _iw, _h - _top - _gy]] call FUNC(body);
private _bw = _iw - ([] call EFUNC(tacpad,scrollW));
switch (_tab) do {
    case "find": {[_body, _bw, _rowH, _target] call FUNC(tabFind)};
    case "medical": {[_body, _bw, _rowH, _man] call FUNC(tabMedical)};
    case "vehicle": {[_body, _bw, _rowH, _target] call FUNC(tabVehicle)};
    case "skills": {[_body, _bw, _rowH, _man] call FUNC(tabSkills)};
    case "actions": {[_body, _bw, _rowH, _man] call FUNC(tabActions)};
    default {
        // A mod's tab, by its function's name; gone (mod not loaded): ACTIONS.
        private _fnc = missionNamespace getVariable [(_added param [_added findIf {(_x # 0) isEqualTo _tab}, []]) param [2, ""], {}];
        if (_fnc isEqualTo {}) then {_fnc = FUNC(tabActions)};
        [_body, _bw, _rowH, _man] call _fnc;
    };
};
