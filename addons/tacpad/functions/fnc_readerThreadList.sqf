#include "script_component.hpp"
/*
 * Author: YonV
 * The picked thread in a list host's third column (FUNC(readerPhone): the ATAK
 * phones, the NGBM handheld's big screen) - the tablet's thread view
 * (FUNC(readerThreadView), FUNC(readerQuick)) at the one text size, one block
 * under the other:
 *
 *     the head      the precedence in plain words and the subject; under it
 *                   THREAD, NET (or TO the asset), OPENED time BY whom, the
 *                   replies and the state
 *     the buttons   NOTIFY: NET / FOLLOWING / MUTED, PIN TO MAP, ACK
 *                   (FUNC(readerThreadAct)), each as wide as its word
 *     the report    the root card as it was sent, label and value
 *                   (FUNC(readerCard))
 *     the messages  two lines each, oldest first, the newest at the foot: who
 *                   and when, then the words - a typed message's text, the
 *                   root's subject, else the card's name; your own on the right
 *     quick replies the tablet's tiles for this thread (FUNC(readerQuickTiles):
 *                   what the asset asked, the support card's row, the one-tap
 *                   replies, the player's Quick replies), its line above them,
 *                   each tile as wide as its words (FUNC(readerTilePress))
 *     the actions   + TEMPLATE, + GRID, + MARKER (its list opens over the
 *                   messages, FUNC(readerMarkers)), CALL when a mod has calling
 *     the line      a message line and SEND, into this thread (FUNC(phoneLine)),
 *                   when the thread takes typing; else THREAD CLOSED / NO REPLY
 *
 * Short threads sit at the column's foot; long ones scroll (FUNC(readerPhone)
 * opens a thread at its foot and keeps its place on a redraw).
 *
 * Arguments:
 * 0: Thread <HASHMAP>
 * 1: Messages, root first <ARRAY>
 * 2: [x, width] of the column, in the content group's coordinates <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_thread, _messages, [0, _detailW]] call tacbft_tacpad_fnc_readerThreadList
 *
 * Public: No
 */

params [["_thread", createHashMap, [createHashMap]], ["_messages", [], [[]]], ["_pane", [0, 0], [[]], 2]];

private _display = uiNamespace getVariable [QGVAR(reader), displayNull];
if (isNull _display) exitWith {};
private _root = (_display displayCtrl IDC_RD_ROOT) controlsGroupCtrl IDC_RD_CONTENT;
if (isNull _root) exitWith {};

_pane params ["_dx", "_dw"];

private _ink = ["ink"] call FUNC(theme);
private _dim = ["dim"] call FUNC(theme);
private _accent = ["accent"] call FUNC(theme);
private _line = ["line"] call FUNC(theme);
private _lineH = [TEXT_BODY] call FUNC(textH);
private _padX = LIST_PAD_X;
private _gapY = LIST_GAP_Y;
private _oneH = LIST_ROW_ONE;
private _twoH = LIST_ROW_TWO;
private _ruleH = RULE_THIN * pixelH;
private _x0 = _dx + _padX;
private _innerW = _dw - 2 * _padX;
private _h = (ctrlPosition _root) # 3;

private _threadId = _thread getOrDefault ["id", ""];
private _closed = (_thread getOrDefault ["closed", false]) isEqualTo true
    || {(_thread getOrDefault ["status", ""]) in THREAD_OVER_STATES};
private _legal = [_threadId, _thread] call FUNC(threadLegal);
private _free = "freetext" in _legal;
private _root0 = _messages param [0, createHashMap];

// ---- what goes in it, laid out before it is drawn --------------------------------
// A button row: [word, style, code, variables] each, flowed as many to a row
// as fit; [[x, row], ...] and the rows it took.
private _fnc_flow = {
    params ["_buttons"];
    private _at = [];
    private _bx = _x0;
    private _rows = parseNumber (_buttons isNotEqualTo []);
    {
        private _bw = ([controlNull, [0, 0, 0], _x # 0] call FUNC(phoneButton)) # 1;
        if (_bx > _x0 && {_bx + _bw > _x0 + _innerW}) then {
            _bx = _x0;
            _rows = _rows + 1;
        };
        _at pushBack [_bx, _rows - 1];
        _bx = _bx + _bw + _padX;
    } forEach _buttons;
    [_at, _rows]
};

// NOTIFY / PIN TO MAP / ACK (FUNC(readerThreadView)).
private _over = (missionNamespace getVariable [QEGVAR(messaging,threadFollow), createHashMap]) getOrDefault [_threadId, -1];
private _ackId = switch (true) do {
    case ("roger" in _legal): {"roger"};
    case (_free): {"freetext"};
    default {""};
};
private _heads = [
    [["NOTIFY: NET", "FOLLOWING", "MUTED"] select (_over + 1), "line", {["follow", _this # 0] call FUNC(readerThreadAct)}, [[QGVAR(followThread), _threadId]]],
    ["PIN TO MAP", "line", {["pin"] call FUNC(readerThreadAct)}, []],
    [["ACK", "CLOSED"] select _closed, ["dim", "fill"] select (_ackId isNotEqualTo ""), {["ack", _this # 0] call FUNC(readerThreadAct)}, [[QGVAR(ackTemplate), _ackId]]]
];
// The tiles (FUNC(readerQuickTiles)).
([_thread, _messages, _legal] call FUNC(readerQuickTiles)) params ["_kicker", "_tiles", "", ["_alert", false]];
private _freeKey = ((["freetext"] call EFUNC(messaging,template)) getOrDefault ["order", []]) param [0, CHAT_FREE_KEY];
private _tileButtons = _tiles apply {
    _x params ["_word", "_act", "_id", "_payload"];
    [toUpper _word, "line", {_this call FUNC(readerTilePress)}, [
        [QGVAR(quickAct), _act], [QGVAR(quickId), _id], [QGVAR(quickPayload), _payload], [QGVAR(quickText), _word], [QGVAR(quickKey), _freeKey]
    ]]
};
// + TEMPLATE, + GRID, + MARKER, CALL (FUNC(readerQuick)).
private _callUids = ((_messages apply {_x getOrDefault ["fromUid", ""]}) + (_thread getOrDefault ["participants", []])) select {
    _x isEqualType "" && _x isNotEqualTo ""
};
_callUids = _callUids arrayIntersect _callUids;
private _markerOpen = GVAR(readerMarkers) && _free;
private _actions = [
    ["+ TEMPLATE", ["dim", "line"] select !_closed, {["template"] call FUNC(readerThreadAct)}, []],
    ["+ GRID", ["dim", "line"] select _free, {["grid"] call FUNC(readerThreadAct)}, []],
    ["+ MARKER", ["dim", ["line", "fill"] select _markerOpen] select _free, {["marker"] call FUNC(readerThreadAct)}, []]
];
if ("dial" in GVAR(callHooks)) then {
    private _reachable = ([_callUids] call FUNC(readerCallUnits)) isNotEqualTo [];
    _actions pushBack ["CALL", ["dim", "line"] select _reachable, compile format [
        "private _units = [%1] call %2; if (_units isEqualTo []) exitWith {['READER', 'CALL - nobody on this thread is in game', 'normal'] call %3}; [_units] call (%4 get 'dial')",
        str _callUids, QFUNC(readerCallUnits), QEFUNC(messaging,notify), QGVAR(callHooks)
    ], []];
};
([_heads] call _fnc_flow) params ["_headAt", "_headRows"];
([_tileButtons] call _fnc_flow) params ["_tileAt", "_tileRows"];
([_actions] call _fnc_flow) params ["_actAt", "_actRows"];

// The report card's height: drawn once out of sight to measure it.
private _measure = _display ctrlCreate [QGVAR(bodyPlain), -1, _root];
_measure ctrlSetPosition [0, 0, 0, 0];
_measure ctrlCommit 0;
private _cardH = [_measure, _root0, [_x0, 0, _innerW]] call FUNC(readerCard);
ctrlDelete _measure;
if (_cardH > 0) then {_cardH = _cardH + _gapY};

private _rowsH = {
    params ["_n"];
    _n * (_oneH + _gapY)
};
private _total = _oneH + _oneH + ([_headRows] call _rowsH) + _gapY + _cardH
    + (count _messages) * _twoH + _gapY
    + _oneH + ([_tileRows] call _rowsH)
    + ([_actRows] call _rowsH)
    + _oneH + _gapY;
private _y = (_h - _total) max 0;

// ---- the head ----------------------------------------------------------------------
private _prec = (createHashMapFromArray PHONE_PRECEDENCE) getOrDefault [_thread getOrDefault ["priority", ""], PHONE_ROUTINE];
private _precW = [_prec, true] call FUNC(textWidth);
[_root, [_x0, _y, _precW, _oneH], _prec, _dim, TEXT_BODY, true, "left", false, "", false] call FUNC(drawText);
[_root, [_x0 + _precW + _padX, _y, _innerW - _precW - _padX, _oneH], toUpper (_thread getOrDefault ["subject", ""]), _ink, TEXT_BODY, true, "left", false, "", false] call FUNC(drawText);
_y = _y + _oneH;

private _rowAt = EGVAR(messaging,index) findIf {
    _x isEqualType createHashMap && {(_x getOrDefault ["threadId", ""]) isEqualTo _threadId}
};
private _net = "";
if (_rowAt >= 0) then {_net = ((EGVAR(messaging,index) # _rowAt) getOrDefault ["boxId", ""]) select [2]};
private _asset = "";
if (_net isNotEqualTo "" && !isNil QEFUNC(support,boxName)) then {_asset = [_net] call OPTFUNC(support,boxName)};
private _meta = [format ["THREAD %1", _threadId]];
if (_asset isNotEqualTo "") then {
    _meta pushBack format ["TO %1", _asset];
} else {
    if (_net isNotEqualTo "") then {_meta pushBack format ["%1 NET", _net]};
};
_meta pushBack format ["OPENED %1 BY %2", [_root0 getOrDefault ["sentTime", 0]] call FUNC(clock), _root0 getOrDefault ["fromCallsign", "?"]];
private _replyCount = (count _messages) - 1 max 0;
_meta pushBack format ["%1 %2", _replyCount, ["REPLIES", "REPLY"] select (_replyCount isEqualTo 1)];
_meta pushBack (_thread getOrDefault ["status", ""]);
[_root, [_x0, _y, _innerW, _oneH], toUpper ((_meta select {_x isNotEqualTo ""}) joinString " - "), _dim, TEXT_BODY, false, "left", false, "", false] call FUNC(drawText);
_y = _y + _oneH;

// A row of buttons at their flowed places.
private _fnc_buttons = {
    params ["_buttons", "_at", "_top"];
    {
        _x params ["_word", "_style", "_code", "_vars"];
        (_at # _forEachIndex) params ["_bx", "_row"];
        private _hit = ([_root, [_bx, _top + _row * (_oneH + _gapY), _oneH], _word, _style, _code] call FUNC(phoneButton)) # 0;
        if (!isNull _hit) then {{_hit setVariable _x} forEach _vars};
    } forEach _buttons;
};
[_heads, _headAt, _y] call _fnc_buttons;
_y = _y + ([_headRows] call _rowsH) + _gapY;
[_root, [_x0, _y - _gapY / 2, _innerW, _ruleH], _line] call FUNC(drawFill);

// ---- the report --------------------------------------------------------------------
if (_cardH > 0) then {
    _y = ([_root, _root0, [_x0, _y, _innerW]] call FUNC(readerCard)) + _gapY;
};

// ---- the messages ------------------------------------------------------------------
private _me = getPlayerUID player;
{
    private _mine = (_x getOrDefault ["fromUid", ""]) isEqualTo _me;
    private _align = ["left", "right"] select _mine;
    private _who = [toUpper (_x getOrDefault ["fromCallsign", "?"]), CHAT_WORD_YOU] select _mine;
    private _templateId = _x getOrDefault ["templateId", ""];
    private _words = "";
    if (_templateId isEqualTo "freetext" && {!isNil QEFUNC(messaging,render)}) then {
        _words = [_templateId, _x getOrDefault ["payload", []], false] call EFUNC(messaging,render);
    };
    if (_forEachIndex isEqualTo 0 && !(_words isEqualType "" && _words isNotEqualTo "")) then {
        _words = _thread getOrDefault ["subject", ""];
    };
    if !(_words isEqualType "" && _words isNotEqualTo "") then {
        _words = ([_templateId] call EFUNC(messaging,template)) getOrDefault ["title", ""];
    };
    // One line: the first of a message typed over several.
    _words = (_words splitString toString [13, 10]) param [0, ""];

    private _textY = _y + (_twoH - 2 * _lineH) / 2;
    [_root, [_x0, _textY, _innerW, _lineH], format ["%1  %2", _who, [_x getOrDefault ["sentTime", 0]] call FUNC(clock)], _dim, TEXT_BODY, false, _align, false, "", false] call FUNC(drawText);
    [_root, [_x0, _textY + _lineH, _innerW, _lineH], toUpper _words, _ink, TEXT_BODY, true, _align, false, "", false] call FUNC(drawText);
    _y = _y + _twoH;
    [_root, [_x0, _y - _ruleH, _innerW, _ruleH], _line] call FUNC(drawFill);
} forEach _messages;
_y = _y + _gapY;

// ---- the quick replies -------------------------------------------------------------
[_root, [_x0, _y, _innerW, _oneH], toUpper _kicker, [_dim, _accent] select _alert, TEXT_BODY, true, "left", false, "", false] call FUNC(drawText);
_y = _y + _oneH;
[_tileButtons, _tileAt, _y] call _fnc_buttons;
_y = _y + ([_tileRows] call _rowsH);

// ---- the actions -------------------------------------------------------------------
private _actTop = _y;
[_actions, _actAt, _y] call _fnc_buttons;
_y = _y + ([_actRows] call _rowsH);

// ---- the line ----------------------------------------------------------------------
if (_free) then {
    [_root, [_x0, _y, _innerW]] call FUNC(phoneLine);
} else {
    [_root, [_x0, _y, _innerW, _oneH], [THREAD_LIST_NO_REPLY, THREAD_LIST_CLOSED] select _closed, _dim, TEXT_BODY, false, "left", false, "", false] call FUNC(drawText);
};

// + MARKER's list last, over the messages (it opens upwards from its button).
if (_markerOpen) then {
    private _markerAt = _actAt param [2, [_x0, 0]];
    [_root, [_markerAt # 0, _actTop + (_markerAt # 1) * (_oneH + _gapY), _innerW / 2, _lineH]] call FUNC(readerMarkers);
};
