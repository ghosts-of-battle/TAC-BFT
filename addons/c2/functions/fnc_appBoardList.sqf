#include "script_component.hpp"
/*
 * Author: YonV
 * TAC//C2's BOARD on a list host (HOST_LIST, the ATAK's pane; user,
 * 2026-12-24: "All apps on the ATAK need a redesign to fit on the ATAK"): the
 * board of FUNC(appBoard) as one column of full-width rows, the same data and
 * the same menus (FUNC(boardMenu), drawn as rows in the pane).
 *
 *     a squad         two lines: its name (TIC beside it when called), then
 *                     its override and when it was set, else how many
 *                     measures it tracks; a press opens MENU_SQUAD
 *     what it tracks  two lines each, under its squad: the measure's name,
 *                     then its status and time - or the squad leader's
 *                     distance with no status; a member or a leader opens
 *                     MENU_CELL
 *     COLUMNS         leaders only: what each of the 8 columns tracks, one
 *                     line each; a press opens MENU_COLUMN
 *     LAST REPORT     two lines
 *
 * An open menu takes the pane, a BACK row first. An override being typed is
 * its name line, the line to type in and SET / CANCEL.
 *
 * Arguments:
 * 0: App body <CONTROL>
 * 1: The tab's area [x, y, w, h], relative to the body <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_body, _area] call tacbft_c2_fnc_appBoardList
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_area", [], [[]], 4]];

if (isNull _body) exitWith {};
_area params ["_x0", "_y0", "_w"];
([] call EFUNC(tacpad,theme)) params ["", "_ink", "", "_line"];
private _muted = ["muted"] call EFUNC(tacpad,theme);
private _dim = ["dim"] call EFUNC(tacpad,theme);
private _green = ["swatchGreen"] call EFUNC(tacpad,theme);
private _lineH = [TEXT_BODY] call EFUNC(tacpad,textH);
private _one = LIST_ROW_ONE;
private _two = LIST_ROW_TWO;
private _padX = LIST_PAD_X;
private _gapY = LIST_GAP_Y;
private _innerW = _w - 2 * _padX;
private _rule = RULE_THIN * pixelH;

private _side = side group player;
private _board = [_side] call FUNC(board);
GVAR(boardSeen) = [missionNamespace getVariable [format ["%1_%2", QGVAR(board), [_side] call EFUNC(common,sideToText)], []], CBA_missionTime];
if (count _board isEqualTo 0) exitWith {
    [_body, [_x0 + _padX, _y0, _innerW, _lineH], WORD_NO_BOARD, _ink, TEXT_BODY, true] call EFUNC(tacpad,drawText);
    [_body, [_x0 + _padX, _y0 + _lineH, _innerW, _lineH], WORD_NO_BOARD_WHY, _muted, TEXT_BODY] call EFUNC(tacpad,drawText);
};

// AN OPEN MENU TAKES THE PANE (FUNC(boardMenu) draws it as rows).
if (GVAR(menu) isNotEqualTo []) exitWith {
    [_body, _area] call FUNC(boardMenu);
};

private _fnc_ruleUnder = {
    params ["_bottom"];
    [_body, [_x0 + _padX, _bottom - _rule, _innerW, _rule], _line] call EFUNC(tacpad,drawFill);
};
// Two lines in a row's height, from the row's top.
private _fnc_twoLines = {
    params ["_rowY", "_top", "_topColour", "_bottom", "_bottomColour", ["_indent", 0], ["_topFont", ""]];
    private _inset = (_two - 2 * _lineH) / 2;
    [_body, [_x0 + _padX + _indent, _rowY + _inset, _innerW - _indent, _lineH], _top, _topColour, TEXT_BODY, true, "left", false, _topFont] call EFUNC(tacpad,drawText);
    [_body, [_x0 + _padX + _indent, _rowY + _inset + _lineH, _innerW - _indent, _lineH], _bottom, _bottomColour, TEXT_BODY, false, "left", false, FONT_MONO] call EFUNC(tacpad,drawText);
};

// THE OVERRIDE BEING TYPED: its squad, the line, SET / CANCEL.
if (GVAR(overrideFor) isNotEqualTo "") exitWith {
    private _y = _y0;
    [_body, [_x0 + _padX, _y, _innerW, _one], format [WORD_OVERRIDE_FOR, toUpper GVAR(overrideFor)], _ink, TEXT_BODY, true] call EFUNC(tacpad,drawText);
    _y = _y + _one;
    private _edit = (ctrlParent _body) ctrlCreate [QEGVAR(tacpad,input), -1, _body];
    _edit ctrlSetPosition [_x0 + _padX, _y, _innerW, _one];
    _edit ctrlSetFontHeight ([] call EFUNC(tacpad,fontH));
    _edit ctrlSetText GVAR(overrideText);
    _edit ctrlSetTextColor _ink;
    _edit ctrlSetBackgroundColor _line;
    _edit ctrlCommit 0;
    _edit ctrlAddEventHandler ["KeyUp", {params ["_ctrl"]; GVAR(overrideText) = (ctrlText _ctrl) select [0, OVERRIDE_MAX]}];
    ctrlSetFocus _edit;
    _y = _y + _one + _gapY;
    private _keyW = (_innerW - _padX) / LIST_KEYS_PER_ROW;
    [_body, [_x0 + _padX, _y, _keyW, _one], "SET", "fill", {
        [player, GVAR(overrideFor), GVAR(overrideText)] remoteExecCall [QFUNC(srvOverride), SERVER_OWNER];
        GVAR(overrideFor) = "";
        GVAR(overrideText) = "";
        {[APP_ID] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
        [] call FUNC(boardWait);
    }] call EFUNC(tacpad_apps,appPageButton);
    [_body, [_x0 + 2 * _padX + _keyW, _y, _keyW, _one], "CANCEL", "line", {
        GVAR(overrideFor) = "";
        GVAR(overrideText) = "";
        {[APP_ID] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
    }] call EFUNC(tacpad_apps,appPageButton);
};

private _columns = _board getOrDefault ["columns", []];
private _rows = +(_board getOrDefault ["rows", []]);
// THE VIEW, as on the board (FUNC(appBoard)): squad, his own row only;
// platoon, his platoon's squads when a platoon source is loaded.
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
private _indent = 2 * _padX;
private _y = _y0;

// ---- the squads, each with what it tracks ------------------------------------
{
    private _squad = _x;
    private _member = [player, _squad] call FUNC(isMember);
    private _keys = [_board, _squad] call FUNC(squadKeys);
    private _tracked = {_x isNotEqualTo ""} count _keys;
    private _ticOn = ((_tic getOrDefault [_squad, []]) param [0, false]) isEqualTo true;
    (_override getOrDefault [_squad, []]) params [["_text", ""], ["_set", ""]];

    // The squad: its name, TIC at the right when called; its override, else
    // how many it tracks.
    if (_ticOn) then {
        private _ticW = (WORD_TIC getTextWidth [FONT_LABEL_BOLD, [] call EFUNC(tacpad,fontH)]) + 2 * _padX;
        private _ticRect = [_x0 + _w - _padX - _ticW, _y + (_two - _one) / 2, _ticW, _one];
        [_body, _ticRect, COLOUR_TIC] call EFUNC(tacpad,drawFill);
        [_body, _ticRect, WORD_TIC, COLOUR_INK, TEXT_BODY, true, "center"] call EFUNC(tacpad,drawText);
    };
    private _second = [format [WORD_TRACKS, _tracked], format ["%1  %2", _text, _set]] select (_text isNotEqualTo "");
    [_y, toUpper _squad, _ink, _second, [_muted, COLOUR_AMBER] select (_text isNotEqualTo ""), 0, FONT_MONO] call _fnc_twoLines;
    private _hit = [_body, [_x0, _y, _w, _two], {
        params ["_ctrl"];
        GVAR(menu) = [MENU_SQUAD, _ctrl getVariable QGVAR(rect), _ctrl getVariable QGVAR(squad)];
        {[APP_ID] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
    }] call EFUNC(tacpad,drawHit);
    _hit setVariable [QGVAR(rect), [_x0, _y, _w, _two]];
    _hit setVariable [QGVAR(squad), _squad];
    _y = _y + _two;
    [_y] call _fnc_ruleUnder;

    // What it tracks, unless an override covers it.
    if (_text isNotEqualTo "") then {continue};
    private _group = [_side, _squad] call FUNC(squadGroup);
    private _leaderPos = [getPosATL leader _group, []] select (isNull _group);
    (_orders getOrDefault [_squad, []]) params [["_orderKey", ""], "", ["_reply", ""]];
    {
        private _key = _x;
        if (_key isEqualTo "") then {continue};
        (_status getOrDefault [format [CELL_KEY, _squad, _key], []]) params [["_state", ""], ["_time", ""], "", ["_manual", false]];
        private _cantco = _orderKey isEqualTo _key && _reply isEqualTo REPLY_CANTCO;
        private _words = switch (true) do {
            case (_state isEqualTo STATUS_NA): {[STATUS_NA, true] call FUNC(statusText)};
            case (_state isNotEqualTo ""): {format ["%1 %2%3", [_state, true] call FUNC(statusText), _time, ["", MANUAL_MARK] select _manual]};
            default {[_leaderPos, _key] call FUNC(columnDistance)};
        };
        private _colour = switch (true) do {
            case (_cantco): {COLOUR_AMBER};
            case (_state in STATUSES_DONE): {_green};
            case (_state in [STATUS_HOLDING, STATUS_NA, ""]): {_muted};
            default {_ink};
        };
        [_y, [_key] call FUNC(columnName), _ink, _words, _colour, _indent] call _fnc_twoLines;
        if (_lead || _member) then {
            private _cell = [_body, [_x0, _y, _w, _two], {
                params ["_ctrl"];
                GVAR(menu) = [MENU_CELL, _ctrl getVariable QGVAR(rect), _ctrl getVariable QGVAR(squad), _ctrl getVariable QGVAR(key), _ctrl getVariable QGVAR(column)];
                {[APP_ID] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
            }] call EFUNC(tacpad,drawHit);
            _cell setVariable [QGVAR(rect), [_x0, _y, _w, _two]];
            _cell setVariable [QGVAR(squad), _squad];
            _cell setVariable [QGVAR(key), _key];
            _cell setVariable [QGVAR(column), _forEachIndex];
        };
        _y = _y + _two;
        [_y] call _fnc_ruleUnder;
    } forEach _keys;
} forEach _rows;
if (_rows isEqualTo []) then {
    [_body, [_x0 + _padX, _y, _innerW, _one], WORD_EMPTY, _dim, TEXT_BODY] call EFUNC(tacpad,drawText);
    _y = _y + _one;
};

// ---- the columns, for a leader ---------------------------------------------------
if (_lead) then {
    _y = _y + _gapY;
    [_body, [_x0 + _padX, _y, _innerW, _one], WORD_COLUMNS, _muted, TEXT_BODY, true] call EFUNC(tacpad,drawText);
    _y = _y + _one;
    for "_c" from 0 to (BOARD_COLUMNS - 1) do {
        private _name = [_columns param [_c, ""]] call FUNC(columnName);
        [_body, [_x0 + _padX, _y, _innerW, _one], format [WORD_COLUMN_ROW, _c + 1, [_name, WORD_ADD] select (_name isEqualTo "")], [_ink, _muted] select (_name isEqualTo ""), TEXT_BODY] call EFUNC(tacpad,drawText);
        private _hit = [_body, [_x0, _y, _w, _one], {
            params ["_ctrl"];
            GVAR(menu) = [MENU_COLUMN, _ctrl getVariable QGVAR(rect), _ctrl getVariable QGVAR(column)];
            {[APP_ID] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
        }] call EFUNC(tacpad,drawHit);
        _hit setVariable [QGVAR(rect), [_x0, _y, _w, _one]];
        _hit setVariable [QGVAR(column), _c];
        _y = _y + _one;
        [_y] call _fnc_ruleUnder;
    };
};

// ---- the last report ----------------------------------------------------------------
(_board getOrDefault ["last", ["", ""]]) params [["_last", "", [""]]];
if (_last isNotEqualTo "") then {
    _y = _y + _gapY;
    [_y, WORD_LAST_REPORT, _muted, _last, _ink] call _fnc_twoLines;
};
