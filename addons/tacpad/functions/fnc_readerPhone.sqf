#include "script_component.hpp"
/*
 * Author: YonV
 * TAC//MSG laid out for a list host (HOST_LIST: the ATAK phones' 16:7 screen,
 * the BMS handheld's big screen; user, 2026-12-24: "The messaging app should
 * have chat channels, a message preview and a message column like it does on
 * every device"). The same reader as the tablet's - its data, its presses,
 * its composer - redesigned for a short, wide screen at the one text size:
 *
 *   +-------------------------------------------------------------------+
 *   | [NEW] [CANCEL / BACK]  CHANNEL OR CARD                          X |
 *   +----------+---------------+----------------------------------------+
 *   | CHANNELS | ALL OPEN MINE UNREAD | the channel's conversation,     |
 *   | [x] C2 2 | [ FILTER       ]     | or the picked thread,           |
 *   | [ ] FIRES| FLASH  CONTACT ...   | or the composer;                |
 *   |   CAS    | BRAVO - SALUTE  1204 | quick replies and the message   |
 *   | ALL NETS | ...                  | line and SEND at its foot       |
 *   +----------+----------------------+---------------------------------+
 *
 * CHANNELS (FUNC(readerChannels)) as wide as its longest name, MESSAGES
 * (FUNC(readerThreads)) as wide as its tabs and at least PHONE_LIST_EM text
 * heights, the third column (FUNC(readerNetList), FUNC(readerThreadList),
 * FUNC(composePane)) the rest. Each column scrolls on its own and keeps its
 * place on a redraw. Left under PHONE_STACK_EM text heights for the third
 * column (a panel's screen stood up), one view at a time: the two lists, then
 * the thread or the composer over them with BACK.
 *
 * Called by FUNC(readerDraw) with the old content already gone.
 *
 * Arguments:
 * 0: The reader's window <CONTROL>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_shell] call tacbft_tacpad_fnc_readerPhone
 *
 * Public: No
 */

params [["_shell", controlNull, [controlNull]]];

if (isNull _shell) exitWith {};
private _display = ctrlParent _shell;

// The columns' scroll, kept with what they showed.
private _columns = _shell controlsGroupCtrl IDC_RD_COLUMNS;
if (!isNull _columns) then {
    _display setVariable [QGVAR(phoneScroll), [
        GVAR(readerNet),
        (ctrlScrollValues (_display getVariable [QGVAR(phoneChan), controlNull])) select 0,
        (ctrlScrollValues (_display getVariable [QGVAR(phoneList), controlNull])) select 0
    ]];
    ctrlDelete _columns;
};

(ctrlPosition _shell) params ["", "", "_w", "_h"];
private _ink = ["ink"] call FUNC(theme);
private _dim = ["dim"] call FUNC(theme);
private _padX = LIST_PAD_X;
private _ruleW = RULE_THIN * pixelW;
private _em = ([] call FUNC(fontH)) * pixelW / pixelH;

// ---- the columns' widths -----------------------------------------------------------
private _chanW = [controlNull, 0, true] call FUNC(readerChannels);
private _listW = [controlNull, 0, true] call FUNC(readerThreads);
private _detailW = _w - _chanW - _listW - 2 * _ruleW;
private _open = GVAR(composeOn) || GVAR(readerThread) isNotEqualTo "";
private _stack = _detailW < PHONE_STACK_EM * _em;
if (_stack) then {
    if (_open) then {
        _chanW = 0;
        _listW = 0;
        _detailW = _w;
    } else {
        _listW = _w - _chanW - _ruleW;
        _detailW = 0;
    };
};

// ---- the header --------------------------------------------------------------------
private _lineH = [TEXT_TITLE] call FUNC(textH);
private _headH = LIST_ROW_ONE max _lineH;
private _head = _display ctrlCreate [QGVAR(panel), IDC_RD_PANE_HEAD, _shell];
_head ctrlSetPosition [0, 0, _w, _headH];
_head ctrlCommit 0;
private _bx = _padX;
private _by = (_headH - LIST_ROW_ONE) / 2;

// NEW: a new message on the picked channel (the tablet's NEW).
_bx = _bx + (([_head, [_bx, _by, LIST_ROW_ONE], PHONE_WORD_NEW, "fill", {["", "", false] call FUNC(composeOpen)}] call FUNC(phoneButton)) # 1) + _padX;

// BACK out of a picker; CANCEL a message being written; BACK out of a thread
// when the columns are stacked.
private _back = GVAR(composeOn) && {GVAR(composePick) || GVAR(composeToPick)};
switch (true) do {
    case (_back): {
        _bx = _bx + (([_head, [_bx, _by, LIST_ROW_ONE], COMPOSE_LIST_BACK, "line", {
            [] call FUNC(composeHarvest);
            GVAR(composePick) = false;
            GVAR(composeToPick) = false;
            {[] call FUNC(readerDraw)} call CBA_fnc_execNextFrame;
        }] call FUNC(phoneButton)) # 1) + _padX;
    };
    case (GVAR(composeOn)): {
        _bx = _bx + (([_head, [_bx, _by, LIST_ROW_ONE], PHONE_WORD_CANCEL, "line", {
            GVAR(composeOn) = false;
            GVAR(composePick) = false;
            GVAR(composeToPick) = false;
            GVAR(composeMarker) = "";
            GVAR(composePin) = [];
            GVAR(composePinPick) = false;
            GVAR(composeValues) = createHashMap;
            GVAR(composeGridText) = createHashMap;
            {[] call FUNC(readerDraw)} call CBA_fnc_execNextFrame;
        }] call FUNC(phoneButton)) # 1) + _padX;
    };
    case (_stack && _open): {
        _bx = _bx + (([_head, [_bx, _by, LIST_ROW_ONE], COMPOSE_LIST_BACK, "line", {
            GVAR(readerThread) = "";
            {[] call FUNC(readerDraw)} call CBA_fnc_execNextFrame;
        }] call FUNC(phoneButton)) # 1) + _padX;
    };
};

// The title: the card or the composer's step while writing, else the channel.
private _template = [GVAR(composeTemplate)] call EFUNC(messaging,template);
private _channel = [toUpper GVAR(readerNet), PHONE_WORD_ALL] select (GVAR(readerNet) isEqualTo READER_NET_ALL);
private _title = switch (true) do {
    case (!GVAR(composeOn)): {_channel};
    case (GVAR(composePick)): {COMPOSE_LIST_TITLE_PICK};
    case (GVAR(composeToPick)): {COMPOSE_LIST_TITLE_TO};
    case (GVAR(composeTemplate) isNotEqualTo ""): {toUpper (_template getOrDefault ["title", GVAR(composeTemplate)])};
    default {[COMPOSE_LIST_TITLE_NEW, COMPOSE_LIST_TITLE_REPLY] select (GVAR(composeThread) isNotEqualTo "")};
};
private _closeW = _headH * pixelW / pixelH;
[_head, [_bx, 0, _w - _bx - _closeW - _padX, _headH], _title, _ink, TEXT_TITLE, true, "left", false, "", false] call FUNC(drawText);
// X: the reader closes (FUNC(readerClose): on the device it is the open app).
private _closeRect = [_w - _closeW, 0, _closeW, _headH];
[_head, _closeRect, COMPOSE_LIST_CLOSE, _ink, TEXT_TITLE, true, "center"] call FUNC(drawText);
[_head, _closeRect, {[] call FUNC(readerClose)}] call FUNC(drawHit);
[_head, [0, _headH - RULE_THIN * pixelH, _w, RULE_THIN * pixelH], _dim] call FUNC(drawFill);

// ---- CHANNELS and MESSAGES ---------------------------------------------------------
private _bodyH = _h - _headH;
private _colsW = [0, _chanW + _listW + 2 * _ruleW] select (_chanW + _listW > 0);
_columns = _display ctrlCreate [QGVAR(panel), IDC_RD_COLUMNS, _shell];
_columns ctrlSetPosition [0, _headH, _colsW, _bodyH];
_columns ctrlCommit 0;
(_display getVariable [QGVAR(phoneScroll), ["", 0, 0]]) params ["_wasNet", "_chanAt", "_listAt"];
private _fnc_column = {
    params ["_x0", "_cw", "_draw", "_at"];
    private _group = _display ctrlCreate [QGVAR(body), -1, _columns];
    _group ctrlSetPosition [_x0, 0, _cw, _bodyH];
    _group ctrlCommit 0;
    [_group, _cw] call _draw;
    [_columns, [_x0 + _cw, 0, _ruleW, _bodyH], _dim] call FUNC(drawFill);
    // Its place back; once more next frame, when the group knows its height.
    if (_at > 0) then {
        _group ctrlSetScrollValues [_at, -1];
        [{
            params ["_group", "_at"];
            if (!isNull _group) then {_group ctrlSetScrollValues [_at, -1]};
        }, [_group, _at]] call CBA_fnc_execNextFrame;
    };
    _group
};
private _chan = controlNull;
private _list = controlNull;
if (_chanW > 0) then {
    _chan = [0, _chanW, FUNC(readerChannels), _chanAt] call _fnc_column;
};
if (_listW > 0) then {
    _list = [_chanW + _ruleW, _listW, FUNC(readerThreads), [0, _listAt] select (_wasNet isEqualTo GVAR(readerNet))] call _fnc_column;
};
_display setVariable [QGVAR(phoneChan), _chan];
_display setVariable [QGVAR(phoneList), _list];

// ---- the third column --------------------------------------------------------------
private _content = _display ctrlCreate [QGVAR(body), IDC_RD_CONTENT, _shell];
_content ctrlSetPosition [_colsW, _headH, _detailW, _bodyH];
_content ctrlCommit 0;
private _dw = (_detailW - ([] call FUNC(scrollW))) max 0;

// Which view, and whether it opens at its foot (the newest) or where it was.
private _view = [GVAR(composeOn), GVAR(composePick), GVAR(composeToPick), GVAR(composeTemplate), GVAR(composeThread), GVAR(readerThread), GVAR(readerNet)];
private _fnc_place = {
    (_display getVariable [QGVAR(listScroll), [[], 0]]) params ["_was", "_at"];
    private _same = _was isEqualTo _view;
    private _to = [[1, 0] select GVAR(composeOn), _at] select _same;
    if (_to > 0) then {
        _content ctrlSetScrollValues [_to, -1];
        [{
            params ["_content", "_to"];
            if (!isNull _content) then {_content ctrlSetScrollValues [_to, -1]};
        }, [_content, _to]] call CBA_fnc_execNextFrame;
    };
};

if (_detailW > 0) then {
    switch (true) do {
        // COMPOSING: the composer in this column, the lists kept beside it -
        // a press on a channel is the addressee, as on the tablet.
        case (GVAR(composeOn)): {
            [[0, _dw]] call FUNC(composePane);
        };
        // No thread: the channel's conversation.
        case (GVAR(readerThread) isEqualTo ""): {
            [[0, _dw]] call FUNC(readerNetList);
        };
        default {
            private _cached = (missionNamespace getVariable [QEGVAR(messaging,cache), createHashMap]) getOrDefault [GVAR(readerThread), []];
            if (_cached isEqualTo []) exitWith {
                [_content, [LIST_PAD_X, 0, _dw - 2 * LIST_PAD_X, LIST_ROW_ONE], CHAT_WORD_FETCHING, _dim, TEXT_BODY, false, "left", false, "", false] call FUNC(drawText);
            };
            _cached params ["_thread", "_messages"];
            [_thread, _messages, [0, _dw]] call FUNC(readerThreadList);
        };
    };
    call _fnc_place;
};
[] call FUNC(readerFlash);
