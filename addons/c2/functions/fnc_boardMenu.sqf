#include "script_component.hpp"
/*
 * Author: YonV
 * The board's open menu (GVAR(menu)), drawn under the title, cell or name that
 * was pressed. A press anywhere else closes it.
 *
 *     MENU_COLUMN  TRACK IN THIS COLUMN: the order's measures, then the ones
 *                  drawn in game, then the named map markers; CLEAR
 *     MENU_CELL    the statuses; SET and COMPLETE for leaders; CLEAR; OWN MARKER
 *     MENU_TRACK   OWN MARKER: the measures and map markers the squad may
 *                  track in this column instead (FUNC(srvBoardTrack)); SAME
 *                  AS THE COLUMN
 *     MENU_SQUAD   a member: SET OVERRIDE, CLEAR OVERRIDE, TIC ON, TIC OFF,
 *                  OPEN THREAD. A leader or HQ: OPEN THREAD, MOVE TO,
 *                  HOLD AT, FRAGO, CLEAR OVERRIDE, TIC OFF
 *     MENU_ORDER   MOVE TO / HOLD AT: what the squad tracks in each column. Opens the card in
 *                  TAC//MSG with the squad and the measure filled in
 *
 * Long lists run into more columns, up to MENU_COLUMNS_MAX; what still does
 * not fit is counted on the last line. On a list host (HOST_LIST, the ATAK)
 * the menu takes the pane instead: its title, BACK, then every item a
 * full-width row, the body scrolling.
 *
 * Arguments:
 * 0: App body <CONTROL>
 * 1: The tab's area [x, y, w, h], relative to the body <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_body, _area] call tacbft_c2_fnc_boardMenu
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_area", [], [[]], 4]];

if (isNull _body || {GVAR(menu) isEqualTo []}) exitWith {};
_area params ["_x0", "_y0", "_w", "_h"];
GVAR(menu) params ["_kind", "_rect"];
_rect params ["_rx", "_ry", "", "_itemH"];
([] call EFUNC(tacpad,theme)) params ["_ground", "_ink", "", "_line"];
private _muted = ["muted"] call EFUNC(tacpad,theme);
private _pad = PAD * HOST_W;
private _side = side group player;
private _board = [_side] call FUNC(board);
private _columns = _board getOrDefault ["columns", []];
private _lead = [player] call FUNC(canEdit);

// Each item: [label, code called with its args, args]; code {} is a dead line.
private _title = "";
private _items = [];
switch (_kind) do {
    case MENU_COLUMN: {
        private _column = GVAR(menu) param [2, 0];
        private _fnc_set = {
            params ["_column", "_key"];
            [player, _column, _key] remoteExecCall [QFUNC(srvBoardColumn), SERVER_OWNER];
        };
        _title = "TRACK IN THIS COLUMN";
        private _free = ([] call FUNC(measureList)) select {(_x get "side") isEqualTo _side && {!((_x get "id") in _columns)}};
        {
            private _source = _x;
            {
                _items pushBack [[_x] call FUNC(measureLabel), _fnc_set, [_column, _x get "id"]];
            } forEach (_free select {(_x getOrDefault ["source", SOURCE_GAME]) isEqualTo _source});
        } forEach [SOURCE_ORDER, SOURCE_GAME];
        {
            _x params ["_key", "_label"];
            if !(_key in _columns) then {_items pushBack [_label, _fnc_set, [_column, _key]]};
        } forEach ([] call FUNC(markerList));
        if (_items isEqualTo []) then {_items pushBack [WORD_NO_TRACK, {}, []]};
        _items pushBack ["CLEAR", _fnc_set, [_column, ""]];
    };
    case MENU_CELL: {
        GVAR(menu) params ["", "", ["_squad", ""], ["_key", ""], ["_column", 0]];
        private _fnc_set = {
            params ["_squad", "_key", "_state"];
            [player, _squad, _key, _state] remoteExecCall [QFUNC(srvStatus), SERVER_OWNER];
        };
        _title = format ["%1 - %2", toUpper _squad, [_key] call FUNC(columnName)];
        {
            if (_lead || {!(_x in [STATUS_SET, STATUS_COMPLETE])}) then {
                _items pushBack [[_x] call FUNC(statusText), _fnc_set, [_squad, _key, _x]];
            };
        } forEach STATUSES;
        _items pushBack ["CLEAR", _fnc_set, [_squad, _key, ""]];
        // The squad's own measure or marker for this column (user, 2026-12-20).
        _items pushBack [WORD_OWN_MARKER, {
            params ["_squad", "_column", "_rect"];
            GVAR(menu) = [MENU_TRACK, _rect, _squad, _column];
        }, [_squad, _column, _rect]];
    };
    case MENU_TRACK: {
        GVAR(menu) params ["", "", ["_squad", ""], ["_column", 0]];
        private _fnc_set = {
            params ["_column", "_squad", "_key"];
            [player, _column, _squad, _key] remoteExecCall [QFUNC(srvBoardTrack), SERVER_OWNER];
        };
        _title = format [WORD_OWN_TITLE, toUpper _squad, [_columns param [_column, ""]] call FUNC(columnName)];
        private _taken = [_board, _squad] call FUNC(squadKeys);
        {
            _items pushBack [[_x] call FUNC(measureLabel), _fnc_set, [_column, _squad, _x get "id"]];
        } forEach (([] call FUNC(measureList)) select {
            (_x get "side") isEqualTo _side && {!((_x get "id") in _taken)}
                && {(([_x getOrDefault ["type", ""]] call EFUNC(bft,measureType)) getOrDefault ["board", 0]) isEqualTo 1}
        });
        {
            _x params ["_key", "_label"];
            if !(_key in _taken) then {_items pushBack [_label, _fnc_set, [_column, _squad, _key]]};
        } forEach ([] call FUNC(markerList));
        if (_items isEqualTo []) then {_items pushBack [WORD_NO_TRACK, {}, []]};
        _items pushBack [WORD_SAME_AS_COLUMN, _fnc_set, [_column, _squad, ""]];
    };
    case MENU_SQUAD: {
        private _squad = GVAR(menu) param [2, ""];
        _title = toUpper _squad;
        private _thread = ((_board get "orders") getOrDefault [_squad, []]) param [4, ""];
        private _fnc_thread = {
            params ["_squad", "_thread"];
            if (_thread isEqualTo "") then {
                ["", "", false, format [SQUAD_BOX, _squad]] call EFUNC(tacpad,composeOpen);
            } else {
                [_thread] call EFUNC(tacpad,composeOpen);
            };
        };
        private _fnc_override = {
            params ["_squad", "_text"];
            [player, _squad, _text] remoteExecCall [QFUNC(srvOverride), SERVER_OWNER];
        };
        private _fnc_tic = {
            params ["_squad", "_on"];
            [player, _squad, _on] remoteExecCall [QFUNC(srvTic), SERVER_OWNER];
        };
        private _fnc_order = {
            params ["_squad", "_template", "_rect"];
            GVAR(menu) = [MENU_ORDER, _rect, _squad, _template];
        };
        private _open = ["OPEN THREAD", _fnc_thread, [_squad, _thread]];
        if ([player, _squad] call FUNC(isMember)) then {
            _items = [
                ["SET OVERRIDE", {GVAR(overrideFor) = _this # 0; GVAR(overrideText) = ""}, [_squad]],
                ["CLEAR OVERRIDE", _fnc_override, [_squad, ""]],
                ["TIC ON", _fnc_tic, [_squad, true]],
                ["TIC OFF", _fnc_tic, [_squad, false]],
                _open
            ];
        } else {
            _items = [_open];
            if (_lead || {[player] call FUNC(isHQ)}) then {
                _items append [
                    ["MOVE TO", _fnc_order, [_squad, ORDER_MOVE, _rect]],
                    ["HOLD AT", _fnc_order, [_squad, ORDER_HOLD, _rect]],
                    ["FRAGO", {
                        params ["_thread"];
                        if (_thread isEqualTo "") exitWith {[NOTE_TITLE, "No order has gone to that squad yet.", NOTE_WARN] call EFUNC(notify,notify)};
                        [_thread] call EFUNC(tacpad,composeFrago);
                    }, [_thread]],
                    ["CLEAR OVERRIDE", _fnc_override, [_squad, ""]],
                    ["TIC OFF", _fnc_tic, [_squad, false]]
                ];
            };
        };
    };
    case MENU_ORDER: {
        GVAR(menu) params ["", "", ["_squad", ""], ["_template", ""]];
        _title = format ["%1 %2 - WHICH MEASURE", toUpper _squad, ["HOLD AT", "MOVE TO"] select (_template isEqualTo ORDER_MOVE)];
        {
            private _name = [_x] call FUNC(columnName);
            if (_name isNotEqualTo "") then {
                _items pushBack [_name, {
                    params ["_squad", "_template", "_name"];
                    ["", _template, false, format [SQUAD_BOX, _squad], [[ORDER_SQUAD_KEY, _squad], [ORDER_MEASURE_KEY, _name]]] call EFUNC(tacpad,composeOpen);
                }, [_squad, _template, _name]];
            };
        } forEach ([_board, _squad] call FUNC(squadKeys));
        if (_items isEqualTo []) then {_items = [["NO MEASURES ON THE BOARD", {}, []]]};
    };
};

// ON A LIST HOST (HOST_LIST, the ATAK's pane): the menu takes the pane - its
// title, BACK, then every item a full-width row; the body scrolls.
private _fnc_press = {
    params ["_ctrl"];
    (_ctrl getVariable [QEGVAR(tacpad_apps,pageData), []]) params ["_code", "_args"];
    GVAR(menu) = [];
    _args call _code;
    {
        if ([APP_ID] call EFUNC(tacpad,appAlive)) then {[APP_ID] call EFUNC(tacpad,openApp)};
    } call CBA_fnc_execNextFrame;
    [] call FUNC(boardWait);
};
if (HOST_LIST) exitWith {
    private _one = LIST_ROW_ONE;
    private _padX = LIST_PAD_X;
    private _gapY = LIST_GAP_Y;
    private _innerW = _w - 2 * _padX;
    private _y = _y0;
    [_body, [_x0 + _padX, _y, _innerW, _one], _title, _muted, TEXT_BODY, true] call EFUNC(tacpad,drawText);
    _y = _y + _one;
    [_body, [_x0 + _padX, _y, _innerW, _one], WORD_BACK, "line", {
        GVAR(menu) = [];
        {[APP_ID] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
    }] call EFUNC(tacpad_apps,appPageButton);
    _y = _y + _one + _gapY;
    {
        _x params ["_label", "_code", "_args"];
        [_body, [_x0 + _padX, _y, _innerW, _one], _label, "line", [{}, _fnc_press] select (_code isNotEqualTo {}), [_code, _args]] call EFUNC(tacpad_apps,appPageButton);
        _y = _y + _one + _gapY;
    } forEach _items;
};

// A press anywhere off the menu closes it.
[_body, [_x0, _y0, _w, _h], {
    GVAR(menu) = [];
    {[APP_ID] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
}] call EFUNC(tacpad,drawHit);

// The menu's size: columns of MENU_ROWS lines under a title line.
private _lines = count _items;
private _cols = (ceil (_lines / MENU_ROWS)) min MENU_COLUMNS_MAX max 1;
private _perCol = ceil (_lines / _cols) min MENU_ROWS;
private _shown = (_cols * _perCol) min _lines;
private _colW = _w * MENU_W;
private _menuW = _cols * _colW;
private _menuH = (_perCol + 1) * _itemH;
private _mx = (_rx max _x0) min (_x0 + _w - _menuW);
private _my = _ry + _itemH;
if (_my + _menuH > _y0 + _h) then {_my = (_ry - _menuH) max _y0};

[_body, [_mx, _my, _menuW, _menuH], _ground] call EFUNC(tacpad,drawFill);
[_body, [_mx, _my, _menuW, _menuH], _line] call EFUNC(tacpad,drawFrame);
[_body, [_mx + _pad, _my, _menuW - 2 * _pad, _itemH], _title, _muted, TEXT_LABEL, true, "left", true, "", true] call EFUNC(tacpad,drawText);
for "_i" from 0 to (_shown - 1) do {
    (_items # _i) params ["_label", "_code", "_args"];
    private _ix = _mx + floor (_i / _perCol) * _colW;
    private _iy = _my + (1 + _i mod _perCol) * _itemH;
    private _last = _i isEqualTo (_shown - 1) && _shown < _lines;
    if (_last) then {
        _label = format ["+%1 MORE", _lines - _shown + 1];
        _code = {};
    };
    [_body, [_ix + _pad, _iy, _colW - 2 * _pad, _itemH * 0.9], _label, "line", [{}, _fnc_press] select (_code isNotEqualTo {}), [_code, _args]] call EFUNC(tacpad_apps,appPageButton);
};
