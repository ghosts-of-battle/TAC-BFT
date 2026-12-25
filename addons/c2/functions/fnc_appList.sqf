#include "script_component.hpp"
/*
 * Author: YonV
 * TAC//C2's LIST tab: the filters (O45, FUNC(filterMatch)), then the side's
 * measures that pass, name, who drew it and the distance
 * from here. Leaders, and the man who drew one, may DELETE it. On a list host
 * (HOST_LIST, the ATAK's pane): the filter one line, a measure two lines a row.
 *
 * Arguments:
 * 0: App body <CONTROL>
 * 1: The tab's area [x, y, w, h], relative to the body <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_body, _area] call tacbft_c2_fnc_appList
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_area", [], [[]], 4]];

if (isNull _body) exitWith {};
_area params ["_x0", "_y0", "_w", "_h"];
([] call EFUNC(tacpad,theme)) params ["", "_ink", "_accent"];
private _muted = ["muted"] call EFUNC(tacpad,theme);
private _rowH = ROW_H * EGVAR(tacpad,textScale) * EGVAR(tacpad,uiScale) * HOST_H;
private _pad = PAD * HOST_W;
private _padY = PAD * HOST_H;
private _lead = [player] call FUNC(canEdit);

private _side = side group player;
// SQUAD VIEW (FUNC(viewNow), user 2026-12-24: "you only see your squad"): the
// measures his squad owns, and no filter row to see past it.
private _squadView = ([] call FUNC(viewNow)) isEqualTo VIEW_SQUAD;
private _filter = [FILTER_NOW, FILTER_SQUAD] select _squadView;
private _mine = ([] call FUNC(measureList)) select {(_x get "side") isEqualTo _side && {[_x, _filter] call FUNC(filterMatch)}};
private _y = _y0 + _padY;

// ON A LIST HOST (HOST_LIST, the ATAK's pane): the filter one line - a press
// steps to the next - then the count, then a measure two lines a row (its
// name; who drew it and how far), the picked one outlined, DELETE at its
// right; the body scrolls.
if (HOST_LIST) exitWith {
    private _one = LIST_ROW_ONE;
    private _two = LIST_ROW_TWO;
    private _padX = LIST_PAD_X;
    private _gapY = LIST_GAP_Y;
    private _lineH = [TEXT_BODY] call EFUNC(tacpad,textH);
    private _innerW = _w - 2 * _padX;
    private _line = ["line"] call EFUNC(tacpad,theme);
    _y = _y0 + _gapY;
    if (!_squadView) then {
        private _at = (FILTERS findIf {(_x # 0) isEqualTo _filter}) max 0;
        [_body, [_x0 + _padX, _y, _innerW, _one], format [WORD_LIST_SHOW, (FILTERS # _at) # 1], "line", {
            params ["_ctrl"];
            private _next = FILTERS select (((_ctrl getVariable [QEGVAR(tacpad_apps,pageData), 0]) + 1) mod count FILTERS);
            profileNamespace setVariable [QGVAR(filter), _next # 0];
            [APP_ID, [], true] call EFUNC(tacpad,openApp);
        }, _at] call EFUNC(tacpad_apps,appPageButton);
        _y = _y + _one + _gapY;
    };
    [_body, [_x0 + _padX, _y, _innerW, _one], format [WORD_LIST_COUNT, count _mine, ["S", ""] select (count _mine isEqualTo 1)], _muted, TEXT_BODY, true] call EFUNC(tacpad,drawText);
    _y = _y + _one;
    private _me = getPosATL player;
    private _deleteW = _innerW * LIST_DELETE_K;
    {
        private _uid = (_x get "by") param [0, ""];
        private _locked = (([_x get "type"] call EFUNC(bft,measureType)) getOrDefault ["hudlocked", 0]) isEqualTo 1;
        private _dist = round ([[_me # 0, _me # 1], _x get "shape", _x get "points", _x get "size"] call EFUNC(bft,shapeDistance));
        private _canDelete = _lead || {getPlayerUID player isEqualTo _uid};
        private _textW = _innerW - ([0, _deleteW + _padX] select _canDelete);
        private _inset = (_two - 2 * _lineH) / 2;
        [_body, [_x0 + _padX, _y + _inset, _textW, _lineH], [_x] call FUNC(measureLabel), [_ink, _accent] select _locked, TEXT_BODY, true] call EFUNC(tacpad,drawText);
        [_body, [_x0 + _padX, _y + _inset + _lineH, _textW, _lineH], format [WORD_LIST_BY, toUpper ((_x get "by") param [1, ""]), _dist], _muted, TEXT_BODY, false, "left", false, FONT_MONO] call EFUNC(tacpad,drawText);
        private _pickRect = [_x0, _y, _w - ([0, _deleteW + 2 * _padX] select _canDelete), _two];
        if ((_x get "id") isEqualTo GVAR(listPick)) then {[_body, [_x0, _y, _w, _two], _ink, RULE_THIN] call EFUNC(tacpad,drawFrame)};
        private _pickHit = [_body, _pickRect, {
            params ["_ctrl"];
            private _id = _ctrl getVariable [QGVAR(listPick), ""];
            GVAR(listPick) = ["", _id] select (_id isNotEqualTo GVAR(listPick));
            {[APP_ID] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
        }] call EFUNC(tacpad,drawHit);
        _pickHit setVariable [QGVAR(listPick), _x get "id"];
        if (_canDelete) then {
            [_body, [_x0 + _w - _padX - _deleteW, _y + (_two - _one) / 2, _deleteW, _one], WORD_DELETE, "line", {
                params ["_ctrl"];
                [player, _ctrl getVariable [QEGVAR(tacpad_apps,pageData), ""]] remoteExecCall [QFUNC(srvMeasureDelete), SERVER_OWNER];
            }, _x get "id"] call EFUNC(tacpad_apps,appPageButton);
        };
        _y = _y + _two;
        [_body, [_x0 + _padX, _y - RULE_THIN * pixelH, _innerW, RULE_THIN * pixelH], _line] call EFUNC(tacpad,drawFill);
    } forEach _mine;
};

// THE FILTERS (O45): one row of picks; the pick is kept in the profile and
// carried to the small devices' C2 view (FUNC(pageView)).
private _cellW = (_w - 2 * _pad) / count FILTERS;
if (!_squadView) then {
    {
        _x params ["_id", "_label"];
        [_body, [_x0 + _pad + _forEachIndex * _cellW, _y, _cellW - _pad, _rowH * FILTER_ROW_K], _label, ["line", "fill"] select (_id isEqualTo _filter), {
            params ["_ctrl"];
            profileNamespace setVariable [QGVAR(filter), _ctrl getVariable [QEGVAR(tacpad_apps,pageData), FILTER_EVERYONE]];
            [APP_ID, [], true] call EFUNC(tacpad,openApp);
        }, _id] call EFUNC(tacpad_apps,appPageButton);
    } forEach FILTERS;
    _y = _y + _rowH + _padY;
};
[_body, [_x0 + _pad, _y, _w, _rowH], format ["%1 MEASURE%2 ON THE MAP", count _mine, ["S", ""] select (count _mine isEqualTo 1)], _muted, TEXT_LABEL, true] call EFUNC(tacpad,drawText);
private _listTop = _y + _rowH;
private _bottom = _y0 + _h;
private _me = getPosATL player;
{
    private _ry = _listTop + _forEachIndex * _rowH;
    if (_ry + _rowH > _bottom) exitWith {};
    private _uid = (_x get "by") param [0, ""];
    private _locked = (([_x get "type"] call EFUNC(bft,measureType)) getOrDefault ["hudlocked", 0]) isEqualTo 1;
    private _dist = round ([[_me # 0, _me # 1], _x get "shape", _x get "points", _x get "size"] call EFUNC(bft,shapeDistance));
    [_body, [_x0 + _pad, _ry, _w * 0.5, _rowH], [_x] call FUNC(measureLabel), [_ink, _accent] select _locked, TEXT_BODY, true] call EFUNC(tacpad,drawText);
    [_body, [_x0 + _w * 0.5, _ry, _w * 0.3, _rowH], format ["%1  %2 M", toUpper ((_x get "by") param [1, ""]), _dist], _muted, TEXT_LABEL, true] call EFUNC(tacpad,drawText);
    // THE PICK (MAP FIRST, step 15): a press on the row picks it, ringed and
    // drawn in the accent on the map beside the pane (FUNC(paneLayer)).
    private _pickRect = [_x0, _ry, _w * 0.8, _rowH];
    if ((_x get "id") isEqualTo GVAR(listPick)) then {[_body, _pickRect, _ink, RULE_THIN] call EFUNC(tacpad,drawFrame)};
    private _pickHit = [_body, _pickRect, {
        params ["_ctrl"];
        private _id = _ctrl getVariable [QGVAR(listPick), ""];
        GVAR(listPick) = ["", _id] select (_id isNotEqualTo GVAR(listPick));
        {[APP_ID] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
    }] call EFUNC(tacpad,drawHit);
    _pickHit setVariable [QGVAR(listPick), _x get "id"];
    if (_lead || {getPlayerUID player isEqualTo _uid}) then {
        [_body, [_x0 + _w * 0.82, _ry, _w * 0.18 - _pad, _rowH * 0.9], "DELETE", "line", {
            params ["_ctrl"];
            [player, _ctrl getVariable [QEGVAR(tacpad_apps,pageData), ""]] remoteExecCall [QFUNC(srvMeasureDelete), SERVER_OWNER];
        }, _x get "id"] call EFUNC(tacpad_apps,appPageButton);
    };
} forEach _mine;
