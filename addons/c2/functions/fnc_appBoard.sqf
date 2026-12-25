#include "script_component.hpp"
/*
 * Author: YonV
 * TAC//C2's BOARD tab (TAC-BFT docs/DESIGN_C2_APP.md, Status board): squads
 * down the side, 8 columns of measures or map markers across, a status per
 * cell. Built from the published board (FUNC(board)); every change goes to
 * the server, which publishes the board again.
 *
 *     column title  leaders pick what the column tracks (MENU_COLUMN)
 *     cell          the name of what the squad tracks there - its own pick
 *                   (FUNC(squadKeys)), else the column's - over its status; a
 *                   member or a leader sets either (MENU_CELL). No status: the
 *                   squad leader's distance
 *     squad name    override, TIC, orders, the thread (MENU_SQUAD)
 *
 * An override is drawn amber across the row's 8 cells with its time. A red
 * TIC chip sits left of the name; with ticTop, those rows come first. The
 * foot row is the override being typed, else the last report. A column's title is
 * two lines when one is too narrow. A change made here is drawn as soon as the
 * server has answered (FUNC(boardWait)).
 *
 * Arguments:
 * 0: App body <CONTROL>
 * 1: The tab's area [x, y, w, h], relative to the body <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_body, _area] call tacbft_c2_fnc_appBoard
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_area", [], [[]], 4]];

if (isNull _body) exitWith {};
_area params ["_x0", "_y0", "_w", "_h"];
([] call EFUNC(tacpad,theme)) params ["", "_ink", "", "_line"];
private _muted = ["muted"] call EFUNC(tacpad,theme);
private _dim = ["dim"] call EFUNC(tacpad,theme);
private _surface = ["surface"] call EFUNC(tacpad,theme);
private _pad = PAD * HOST_W;
private _rule = RULE_THIN * pixelH;
private _ruleW = RULE_THIN * pixelW;

private _side = side group player;
private _board = [_side] call FUNC(board);
GVAR(boardSeen) = [missionNamespace getVariable [format ["%1_%2", QGVAR(board), [_side] call EFUNC(common,sideToText)], []], CBA_missionTime];
if (count _board isEqualTo 0) exitWith {
    [_body, [_x0 + _pad, _y0, _w, ROW_H * HOST_H], "NO BOARD YET - THE SERVER PUBLISHES IT AT MISSION START", _muted, TEXT_LABEL, true] call EFUNC(tacpad,drawText);
};

private _columns = _board getOrDefault ["columns", []];
private _rows = +(_board getOrDefault ["rows", []]);
// THE VIEW (FUNC(viewNow), user 2026-12-24): squad, his own row only - "you
// don't see everyone else"; platoon, his platoon's squads when a platoon
// source is loaded, else the whole side's board.
private _mySquad = toUpper groupId group player;
if (([] call FUNC(viewNow)) isEqualTo VIEW_SQUAD) then {
    _rows = _rows select {(toUpper _x) isEqualTo _mySquad};
} else {
    if (!isNil QEFUNC(players,platoonOf)) then {
        private _platoon = toUpper ([_mySquad] call OPTFUNC(players,platoonOf));
        if (_platoon isNotEqualTo "") then {
            _rows = _rows select {(toUpper ([_x] call OPTFUNC(players,platoonOf))) isEqualTo _platoon};
        };
    };
};
private _status = _board get "status";
private _override = _board get "override";
private _tic = _board get "tic";
private _orders = _board get "orders";
if (GVAR(ticTop)) then {
    private _on = _rows select {((_tic getOrDefault [_x, []]) param [0, false]) isEqualTo true};
    _rows = _on + (_rows - _on);
};
private _lead = [player] call FUNC(canEdit);

private _nameW = _w * BOARD_NAME_W;
private _colW = (_w - _nameW) / BOARD_COLUMNS;
private _rowH = _h / (BOARD_HEAD_ROWS + BOARD_ROWS + BOARD_FOOT_ROWS);
private _headH = BOARD_HEAD_ROWS * _rowH;
private _green = ["swatchGreen"] call EFUNC(tacpad,theme);

// ---- the header: the column titles -------------------------------------------
[_body, [_x0 + _pad, _y0, _nameW - _pad, _headH], "SQUAD", _muted, TEXT_LABEL, true, "left", true] call EFUNC(tacpad,drawText);
private _fontH = [] call EFUNC(tacpad,fontH);
private _roomW = _colW - _ruleW - TEXT_SIDES;
// A title too wide for its column, cut at the space that leaves the two halves
// nearest the same width: "INFANTRY" over "025049".
private _fnc_titleLines = {
    params ["_title"];
    private _words = _title splitString " ";
    if (count _words < 2 || {(_title getTextWidth [FONT_LABEL_BOLD, _fontH]) <= _roomW * BOARD_TITLE_K}) exitWith {[_title]};
    private _best = [];
    private _bestW = -1;
    for "_i" from 1 to (count _words - 1) do {
        private _two = [(_words select [0, _i]) joinString " ", (_words select [_i, count _words]) joinString " "];
        private _widest = selectMax (_two apply {_x getTextWidth [FONT_LABEL_BOLD, _fontH]});
        if (_bestW < 0 || _widest < _bestW) then {_best = _two; _bestW = _widest};
    };
    _best
};
for "_c" from 0 to (BOARD_COLUMNS - 1) do {
    private _key = _columns param [_c, ""];
    private _cx = _x0 + _nameW + _c * _colW;
    private _name = [_key] call FUNC(columnName);
    [_body, [_cx, _y0, _colW - _ruleW, _headH], _surface] call EFUNC(tacpad,drawFill);
    // ADD only for a man whose press opens the list.
    private _lines = if (_name isEqualTo "") then {[["", WORD_ADD] select _lead]} else {[_name] call _fnc_titleLines};
    private _lineH = _headH / count _lines;
    {
        [_body, [_cx, _y0 + _forEachIndex * _lineH, _colW - _ruleW, _lineH], _x, _ink, TEXT_LABEL, true, "center", false, "", true] call EFUNC(tacpad,drawText);
    } forEach _lines;
    if (_lead) then {
        private _hit = [_body, [_cx, _y0, _colW - _ruleW, _headH], {
            params ["_ctrl"];
            GVAR(menu) = [MENU_COLUMN, _ctrl getVariable QGVAR(rect), _ctrl getVariable QGVAR(column)];
            {[APP_ID] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
        }] call EFUNC(tacpad,drawHit);
        // The header's lower row: the menu opens under it, a row per line.
        _hit setVariable [QGVAR(rect), [_cx, _y0 + _headH - _rowH, _colW, _rowH]];
        _hit setVariable [QGVAR(column), _c];
    };
};

// ---- the squads ---------------------------------------------------------------
for "_r" from 0 to (BOARD_ROWS - 1) do {
    private _ry = _y0 + _headH + _r * _rowH;
    private _squad = _rows param [_r, ""];
    [_body, [_x0, _ry + _rowH - _rule, _w, _rule], _line] call EFUNC(tacpad,drawFill);
    if (_squad isEqualTo "") then {
        [_body, [_x0 + _pad, _ry, _nameW, _rowH], WORD_EMPTY, _dim, TEXT_LABEL] call EFUNC(tacpad,drawText);
        continue;
    };
    private _member = [player, _squad] call FUNC(isMember);

    // the name, and the TIC chip left of it
    private _ticW = _nameW * BOARD_TIC_W;
    if (((_tic getOrDefault [_squad, []]) param [0, false]) isEqualTo true) then {
        [_body, [_x0, _ry + _rule, _ticW - _ruleW, _rowH - 2 * _rule], COLOUR_TIC] call EFUNC(tacpad,drawFill);
        [_body, [_x0, _ry, _ticW - _ruleW, _rowH], WORD_TIC, COLOUR_INK, TEXT_LABEL, true, "center", false, "", true] call EFUNC(tacpad,drawText);
    };
    [_body, [_x0 + _ticW, _ry, _nameW - _ticW, _rowH], toUpper _squad, _ink, TEXT_LABEL, true, "left", false, FONT_MONO, true] call EFUNC(tacpad,drawText);
    private _hit = [_body, [_x0, _ry, _nameW, _rowH], {
        params ["_ctrl"];
        GVAR(menu) = [MENU_SQUAD, _ctrl getVariable QGVAR(rect), _ctrl getVariable QGVAR(squad)];
        {[APP_ID] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
    }] call EFUNC(tacpad,drawHit);
    _hit setVariable [QGVAR(rect), [_x0, _ry, _nameW, _rowH]];
    _hit setVariable [QGVAR(squad), _squad];

    // an override covers the 8 cells
    (_override getOrDefault [_squad, []]) params [["_text", ""], ["_set", ""]];
    if (_text isNotEqualTo "") then {
        [_body, [_x0 + _nameW, _ry + _rule, _w - _nameW, _rowH - 2 * _rule], COLOUR_AMBER] call EFUNC(tacpad,drawFill);
        [_body, [_x0 + _nameW + _pad, _ry, _w - _nameW - 2 * _pad, _rowH], format ["%1   %2", _text, _set], [0, 0, 0, 1], TEXT_LABEL, true, "left", false, "", true] call EFUNC(tacpad,drawText);
        continue;
    };

    // the cells
    private _group = [_side, _squad] call FUNC(squadGroup);
    private _leaderPos = [getPosATL leader _group, []] select (isNull _group);
    (_orders getOrDefault [_squad, []]) params [["_orderKey", ""], "", ["_reply", ""]];
    private _keys = [_board, _squad] call FUNC(squadKeys);
    for "_c" from 0 to (BOARD_COLUMNS - 1) do {
        private _key = _keys param [_c, ""];
        if (_key isEqualTo "") then {continue};
        private _cx = _x0 + _nameW + _c * _colW;
        (_status getOrDefault [format [CELL_KEY, _squad, _key], []]) params [["_state", ""], ["_time", ""], "", ["_manual", false]];
        private _cantco = _orderKey isEqualTo _key && _reply isEqualTo REPLY_CANTCO;
        private _fill = switch (true) do {
            case (_cantco): {COLOUR_AMBER};
            case (_state in STATUSES_DONE): {_green};
            case (_state isEqualTo STATUS_NA): {_surface};
            default {[]};
        };
        if (_fill isNotEqualTo []) then {
            [_body, [_cx, _ry + _rule, _colW - _ruleW, _rowH - 2 * _rule], _fill] call EFUNC(tacpad,drawFill);
        };
        private _text = switch (true) do {
            case (_state isEqualTo STATUS_NA): {""};
            case (_state isNotEqualTo ""): {format ["%1 %2%3", [_state, true] call FUNC(statusText), _time, ["", MANUAL_MARK] select _manual]};
            default {[_leaderPos, _key] call FUNC(columnDistance)};
        };
        private _colour = switch (true) do {
            case (_cantco): {[0, 0, 0, 1]};
            case (_state in STATUSES_DONE): {COLOUR_INK};
            case (_state in [STATUS_HOLDING, ""]): {_muted};
            default {_ink};
        };
        // The name of what the squad tracks stays over its status (user,
        // 2026-12-20: "the original control name still needs to be seen after
        // a state is set").
        private _nameColour = [_colour, _ink] select (_state in [STATUS_HOLDING, ""]);
        [_body, [_cx, _ry, _colW - _ruleW, _rowH / 2], [_key] call FUNC(columnName), _nameColour, TEXT_LABEL, true, "center", false, "", true] call EFUNC(tacpad,drawText);
        [_body, [_cx, _ry + _rowH / 2, _colW - _ruleW, _rowH / 2], _text, _colour, TEXT_LABEL, false, "center", false, FONT_MONO, true] call EFUNC(tacpad,drawText);
        if (_lead || _member) then {
            private _cell = [_body, [_cx, _ry, _colW - _ruleW, _rowH], {
                params ["_ctrl"];
                GVAR(menu) = [MENU_CELL, _ctrl getVariable QGVAR(rect), _ctrl getVariable QGVAR(squad), _ctrl getVariable QGVAR(key), _ctrl getVariable QGVAR(column)];
                {[APP_ID] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
            }] call EFUNC(tacpad,drawHit);
            _cell setVariable [QGVAR(rect), [_cx, _ry, _colW, _rowH]];
            _cell setVariable [QGVAR(squad), _squad];
            _cell setVariable [QGVAR(key), _key];
            _cell setVariable [QGVAR(column), _c];
        };
    };
};

// ---- the foot: the override being typed, else the last report -------------------
private _fy = _y0 + _headH + BOARD_ROWS * _rowH;
if (GVAR(overrideFor) isNotEqualTo "") then {
    [_body, [_x0 + _pad, _fy, _nameW - _pad, _rowH], toUpper GVAR(overrideFor), _ink, TEXT_LABEL, true, "left", false, FONT_MONO, true] call EFUNC(tacpad,drawText);
    private _edit = (ctrlParent _body) ctrlCreate [QEGVAR(tacpad,input), -1, _body];
    _edit ctrlSetPosition [_x0 + _nameW, _fy, _colW * 6 - _pad, _rowH];
    _edit ctrlSetFontHeight ([] call EFUNC(tacpad,fontH));
    _edit ctrlSetText GVAR(overrideText);
    _edit ctrlSetTextColor _ink;
    _edit ctrlSetBackgroundColor _line;
    _edit ctrlCommit 0;
    _edit ctrlAddEventHandler ["KeyUp", {params ["_ctrl"]; GVAR(overrideText) = (ctrlText _ctrl) select [0, OVERRIDE_MAX]}];
    ctrlSetFocus _edit;
    [_body, [_x0 + _nameW + _colW * 6, _fy, _colW - _pad, _rowH], "SET", "fill", {
        [player, GVAR(overrideFor), GVAR(overrideText)] remoteExecCall [QFUNC(srvOverride), SERVER_OWNER];
        GVAR(overrideFor) = "";
        GVAR(overrideText) = "";
        {[APP_ID] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
        [] call FUNC(boardWait);
    }] call EFUNC(tacpad_apps,appPageButton);
    [_body, [_x0 + _nameW + _colW * 7, _fy, _colW - _pad, _rowH], "CANCEL", "line", {
        GVAR(overrideFor) = "";
        GVAR(overrideText) = "";
        {[APP_ID] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
    }] call EFUNC(tacpad_apps,appPageButton);
} else {
    (_board getOrDefault ["last", ["", ""]]) params [["_last", "", [""]]];
    [_body, [_x0 + _pad, _fy, _w - 2 * _pad, _rowH], _last, _muted, TEXT_LABEL, false, "left", false, FONT_MONO, true] call EFUNC(tacpad,drawText);
};

if (GVAR(menu) isNotEqualTo []) then {
    [_body, _area] call FUNC(boardMenu);
};
