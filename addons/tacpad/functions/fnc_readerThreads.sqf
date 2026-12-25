#include "script_component.hpp"
/*
 * Author: YonV
 * The MESSAGES column of a list host's reader (FUNC(readerPhone)) - the
 * tablet's thread list (FUNC(readerList)) at the one text size: the tabs ALL,
 * OPEN, MINE, UNREAD with their counts on one line, each as wide as its words;
 * the filter box (subject, report type, grid, call sign; Enter applies it);
 * then the picked channel's threads newest first (FUNC(readerThreadRows)), two
 * lines each - the precedence in plain words and the subject, then who opened
 * it (once the thread is fetched), its report type, its unread count and the
 * time of its last traffic. A closed thread is dim; the picked one outlined.
 * A press opens the thread in the third column.
 *
 * Arguments:
 * 0: The column's group <CONTROL>
 * 1: Width <NUMBER>
 * 2: Measure only - return the width it needs and draw nothing <BOOL> (optional, default false)
 *
 * Return Value:
 * Measured: the width the tabs need, at least PHONE_LIST_EM text heights;
 * drawn: the height it took <NUMBER>
 *
 * Example:
 * private _w = [controlNull, 0, true] call tacbft_tacpad_fnc_readerThreads
 *
 * Public: No
 */

params [["_group", controlNull, [controlNull]], ["_w", 0, [0]], ["_measure", false, [false]]];

([] call FUNC(readerThreadRows)) params ["_tabs", "_rows"];
_tabs = _tabs apply {[_x # 0, format ["%1 %2", _x # 1, _x # 2]]};
private _padX = LIST_PAD_X;
private _wordsW = _tabs apply {[_x # 1, true] call FUNC(textWidth)};
private _sumW = 0;
{_sumW = _sumW + _x} forEach _wordsW;

if (_measure) exitWith {
    (_sumW + (count _tabs + 1) * _padX + ([] call FUNC(scrollW))) max (PHONE_LIST_EM * ([] call FUNC(fontH)) * pixelW / pixelH)
};
if (isNull _group) exitWith {0};

private _ink = ["ink"] call FUNC(theme);
private _dim = ["dim"] call FUNC(theme);
private _accent = ["accent"] call FUNC(theme);
private _line = ["line"] call FUNC(theme);
private _lineH = [TEXT_BODY] call FUNC(textH);
private _oneH = LIST_ROW_ONE;
private _twoH = LIST_ROW_TWO;
private _ruleH = RULE_THIN * pixelH;
private _innerW = _w - ([] call FUNC(scrollW));
private _textW = _innerW - 2 * _padX;

// THE TABS, the air between them shared out.
private _air = ((_innerW - _sumW) / (count _tabs + 1)) max 0;
private _tx = _air;
{
    _x params ["_key", "_label"];
    private _on = _key isEqualTo GVAR(readerTab);
    private _tabW = _wordsW # _forEachIndex;
    [_group, [_tx, 0, _tabW, _oneH], _label, [_dim, _accent] select _on, TEXT_BODY, true, "center", false, "", false] call FUNC(drawText);
    if (_on) then {[_group, [_tx, _oneH - 2 * _ruleH, _tabW, 2 * _ruleH], _accent] call FUNC(drawFill)};
    private _hit = [_group, [_tx - _air / 2, 0, _tabW + _air, _oneH], {
        params ["_ctrl"];
        GVAR(readerTab) = _ctrl getVariable [QGVAR(tab), "all"];
        {[] call FUNC(readerDraw)} call CBA_fnc_execNextFrame;
    }] call FUNC(drawHit);
    _hit setVariable [QGVAR(tab), _key];
    _tx = _tx + _tabW + _air;
} forEach _tabs;
[_group, [0, _oneH - _ruleH, _innerW, _ruleH], _line] call FUNC(drawFill);

// THE FILTER BOX: the words kept on every key, applied on Enter (FUNC(readerList)).
private _y = _oneH + LIST_GAP_Y;
private _boxRect = [_padX, _y, _textW, _oneH];
[_group, _boxRect, ["surface"] call FUNC(theme)] call FUNC(drawFill);
[_group, _boxRect, _line, RULE_THIN] call FUNC(drawFrame);
private _hint = controlNull;
if (GVAR(readerFilter) isEqualTo "") then {
    _hint = [_group, [2 * _padX, _y, _textW - 2 * _padX, _oneH], PHONE_WORD_FILTER, _dim, TEXT_BODY, false, "left", false, "", false] call FUNC(drawText);
};
private _old = (ctrlParent _group) displayCtrl IDC_RD_FILTER;
if (!isNull _old) then {ctrlDelete _old};
private _box = (ctrlParent _group) ctrlCreate [QGVAR(input), IDC_RD_FILTER, _group];
_box ctrlSetPosition _boxRect;
_box ctrlSetTextColor _ink;
_box ctrlSetFontHeight ([] call FUNC(fontH));
_box ctrlSetText GVAR(readerFilter);
_box ctrlCommit 0;
_box setVariable [QGVAR(hint), _hint];
_box ctrlAddEventHandler ["KeyDown", {
    params ["_ctrl"];
    private _hint = _ctrl getVariable [QGVAR(hint), controlNull];
    if (!isNull _hint) then {_hint ctrlShow false};
    false
}];
_box ctrlAddEventHandler ["KeyUp", {
    params ["_ctrl", "_key"];
    GVAR(readerFilter) = trim (ctrlText _ctrl);
    if (_key in [READER_KEY_ENTER, READER_KEY_NUM_ENTER]) then {
        {
            [] call FUNC(readerDraw);
            private _d = uiNamespace getVariable [QGVAR(reader), displayNull];
            if (!isNull _d) then {ctrlSetFocus (_d displayCtrl IDC_RD_FILTER)};
        } call CBA_fnc_execNextFrame;
    };
    false
}];
_y = _y + _oneH + LIST_GAP_Y;
[_group, [0, _y - _ruleH, _innerW, _ruleH], _line] call FUNC(drawFill);

if (_rows isEqualTo []) exitWith {
    private _empty = switch (true) do {
        case (GVAR(readerFilter) isNotEqualTo ""): {PHONE_WORD_NO_MATCH};
        case (GVAR(readerNet) isEqualTo READER_NET_ALL): {format [PHONE_WORD_NONE, PHONE_WORD_ALL]};
        default {format [PHONE_WORD_NONE, toUpper GVAR(readerNet)]};
    };
    [_group, [_padX, _y, _textW, _oneH], _empty, _dim, TEXT_BODY, false, "left", false, "", false] call FUNC(drawText);
    _y + _oneH
};

// THE THREADS, two lines each.
private _cache = missionNamespace getVariable [QEGVAR(messaging,cache), createHashMap];
private _words = createHashMapFromArray PHONE_PRECEDENCE;
{
    private _id = _x getOrDefault ["threadId", ""];
    private _picked = _id isEqualTo GVAR(readerThread);
    private _closed = (_x getOrDefault ["status", ""]) in THREAD_OVER_STATES;
    private _unread = _x getOrDefault ["unread", 0];
    private _head = [_ink, _dim] select _closed;
    private _textY = _y + (_twoH - 2 * _lineH) / 2;

    // Line 1: the precedence word, then the subject (bold while unread).
    private _prec = _words getOrDefault [_x getOrDefault ["priority", ""], PHONE_ROUTINE];
    private _precW = [_prec, true] call FUNC(textWidth);
    [_group, [_padX, _textY, _precW, _lineH], _prec, _dim, TEXT_BODY, true, "left", false, "", false] call FUNC(drawText);
    [_group, [_padX + _precW + _padX, _textY, _textW - _precW - _padX, _lineH], toUpper (_x getOrDefault ["subject", ""]), _head, TEXT_BODY, _unread > 0, "left", false, "", false] call FUNC(drawText);

    // Line 2: who opened it, its type, its unread count; the time at the right.
    private _meta = [];
    private _opener = ((_cache getOrDefault [_id, []]) param [1, []]) param [0, createHashMap];
    private _from = _opener getOrDefault ["fromCallsign", ""];
    if (_from isEqualType "" && _from isNotEqualTo "") then {_meta pushBack toUpper _from};
    private _type = ([_x getOrDefault ["templateId", ""]] call EFUNC(messaging,template)) getOrDefault ["short", ""];
    if (_type isEqualType "" && _type isNotEqualTo "") then {_meta pushBack toUpper _type};
    if (_unread > 0) then {_meta pushBack format [PHONE_WORD_UNREAD, _unread]};
    private _clock = [_x getOrDefault ["lastActivity", 0]] call FUNC(clock);
    private _clockW = [_clock] call FUNC(textWidth);
    [_group, [_padX, _textY + _lineH, _textW - _clockW - _padX, _lineH], _meta joinString " - ", [_dim, _accent] select (_unread > 0 && !_closed), TEXT_BODY, false, "left", false, "", false] call FUNC(drawText);
    [_group, [_innerW - _padX - _clockW, _textY + _lineH, _clockW, _lineH], _clock, _dim, TEXT_BODY, false, "right", false, FONT_MONO, false] call FUNC(drawText);

    if (_picked) then {[_group, [_ruleH, _y + _ruleH, _innerW - 2 * _ruleH, _twoH - 2 * _ruleH], _ink, RULE_THICK] call FUNC(drawFrame)};
    private _hit = [_group, [0, _y, _innerW, _twoH], {
        params ["_ctrl"];
        private _id = _ctrl getVariable [QGVAR(threadId), ""];
        if (_id isEqualTo "") exitWith {};
        [_id] call FUNC(readerPick);
    }] call FUNC(drawHit);
    _hit setVariable [QGVAR(threadId), _id];
    _y = _y + _twoH;
    [_group, [_padX, _y - _ruleH, _textW, _ruleH], _line] call FUNC(drawFill);
} forEach _rows;
_y
