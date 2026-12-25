#include "script_component.hpp"
/*
 * Author: YonV
 * The reader's thread list (handoff 1a, pane 2): the filter box and NEW, the
 * ALL / OPEN / MINE / UNREAD tabs, and one row per thread, newest first.
 *
 * THE FILTER IS A REAL BOX. Typing does not redraw - a redraw throws the edit
 * away mid-word - so the text is kept on every key and applied on Enter, and
 * the new box comes back with the caret in it.
 *
 * The tabs are filters over the same rows and keep the meanings they had:
 * OPEN is not CLOSED or ABORTED, MINE is what this player has claimed, UNREAD is
 * what is still unread - the index carries no per-player acknowledgement, and
 * unread is the nearest thing it has to "waiting on you".
 *
 * Arguments:
 * 0: Content group <CONTROL>
 * 1: Left edge of the list <NUMBER>
 * 2: List width <NUMBER>
 * 3: List height <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_root, _lx, _listW, _h] call tacbft_tacpad_fnc_readerList
 *
 * Public: No
 */

params [["_root", controlNull, [controlNull]], ["_lx", 0, [0]], ["_listW", 0, [0]], ["_h", 0, [0]]];

if (isNull _root) exitWith {};

([] call FUNC(theme)) params ["_ground", "_ink", "_accent"];
private _surface = ["surface"] call FUNC(theme);
private _muted = ["muted"] call FUNC(theme);
private _dim = ["dim"] call FUNC(theme);

private _pad = PAD * HOST_W;
private _padY = PAD * HOST_H;
private _rowH = ROW_H * GVAR(textScale) * GVAR(uiScale) * HOST_H;
private _side = READER_INSET * _pad;
private _ruleH = RULE_THICK * pixelH;

// ------------------------------------------------------------ filter + NEW --
private _y = READER_INSET * _padY;
private _btnH = ([READER_SUBJECT_SIZE] call FUNC(textH)) + 3 * _padY;
// MAP FIRST's WIDE pane has NEW in its header (FUNC(readerDraw)).
private _paneMode = (uiNamespace getVariable [QGVAR(paneHandler), {}]) isNotEqualTo {};
private _newW = [_listW * 0.24, 0] select _paneMode;
private _boxW = _listW - _newW - 2 * _side - _pad * 2;

[_root, [_lx + _side, _y, _boxW, _btnH], _surface] call FUNC(drawFill);
[_root, [_lx + _side, _y, _boxW, _btnH], _dim, RULE_THIN] call FUNC(drawFrame);

private _hint = controlNull;
if (GVAR(readerFilter) isEqualTo "") then {
    _hint = [_root, [_lx + _side + _pad * 2, _y, _boxW - _pad * 4, _btnH], "Filter traffic - type, grid, callsign", _dim, READER_PREVIEW_SIZE] call FUNC(drawText);
};

if (!_paneMode) then {
    private _newX = _lx + _listW - _side - _newW;
    [_root, [_newX, _y, _newW, _btnH], _accent] call FUNC(drawFill);
    [_root, [_newX, _y, _newW, _btnH], "NEW", _ground, READER_BTN_SIZE, true, "center"] call FUNC(drawText);
    // NEW OPENS THE RIGHT PANE, not a window - the traffic stays on screen.
    [_root, [_newX, _y, _newW, _btnH], {
        ["", "", false] call FUNC(composeOpen);
    }] call FUNC(drawHit);
};

// The box itself, last in its rectangle so it sits over its own frame and hint.
private _old = (ctrlParent _root) displayCtrl IDC_RD_FILTER;
if (!isNull _old) then {ctrlDelete _old};
private _box = (ctrlParent _root) ctrlCreate [QGVAR(input), IDC_RD_FILTER, _root];
_box ctrlSetPosition [_lx + _side + _pad, _y, _boxW - _pad * 2, _btnH];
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

_y = _y + _btnH + READER_INSET * _padY;
[_root, [_lx, _y, _listW, _ruleH], _dim] call FUNC(drawFill);
_y = _y + _ruleH;

// ------------------------------------------------------------------- rows ---
// The picked net's threads through the filter and the tab, newest first
// (FUNC(readerThreadRows), shared with a list host's list).
([] call FUNC(readerThreadRows)) params ["_tabs", "_tabbed"];
_tabs = _tabs apply {[_x # 0, format ["%1 %2", _x # 1, _x # 2]]};

// ------------------------------------------------------------------- tabs ---
private _tabH = _rowH * 1.4;
// EACH TAB AS WIDE AS ITS WORD (user, 2026-12-13: "wraped text hidden"): four equal
// quarters cut UNREAD and left air beside ALL. The air is shared out evenly.
private _fontH = [] call FUNC(fontH);
private _wordsW = _tabs apply {(_x # 1) getTextWidth [FONT_LABEL_BOLD, _fontH]};
private _sumW = 0;
{_sumW = _sumW + _x} forEach _wordsW;
private _air = (_listW - _side - _sumW) / count _tabs;

// The rule under the strip first, so the active tab's underline lands ON it, as
// the design has it, rather than being painted over.
[_root, [_lx, _y + _tabH, _listW, _ruleH], _dim] call FUNC(drawFill);

private _tx = _lx + _side;
{
    _x params ["_key", "_label"];
    private _on = _key == GVAR(readerTab);
    private _tabW = (_wordsW # _forEachIndex) + _air;

    [_root, [_tx, _y, _tabW, _tabH], _label, [_muted, _accent] select _on, READER_K_SIZE, true] call FUNC(drawText);
    if (_on) then {
        [_root, [_tx, _y + _tabH, (_wordsW # _forEachIndex) + _air / 2, _ruleH], _accent] call FUNC(drawFill);
    };

    private _hit = [_root, [_tx, _y, _tabW, _tabH], {
        params ["_ctrl"];
        GVAR(readerTab) = _ctrl getVariable [QGVAR(tab), "all"];
        {[] call FUNC(readerDraw)} call CBA_fnc_execNextFrame;
    }] call FUNC(drawHit);
    _hit setVariable [QGVAR(tab), _key];
    _tx = _tx + _tabW;
} forEach _tabs;

_y = _y + _tabH + _ruleH;

private _total = count _tabbed;

// ONE EMPTY STATE, HERE, NAMING THE NET (tablet review 2026-11-01, 3.1): the
// thread pane beside it draws nothing until a thread is picked, so the list
// says it once - "No traffic on C2" - rather than two panes each saying so.
if (_tabbed isEqualTo []) exitWith {
    private _empty = switch (true) do {
        case (GVAR(readerFilter) isNotEqualTo ""): {"Nothing matches the filter"};
        case (GVAR(readerNet) == "ALL"): {"No traffic on any net"};
        default {format ["No traffic on %1", GVAR(readerNet)]};
    };
    [_root, [_lx + _side, _y + _padY * 2, _listW - 2 * _side, _rowH], _empty, _dim, READER_BODY_SIZE] call FUNC(drawText);
};

// The meta line is the priority chip's height (FUNC(readerRow)).
private _entryH = _rowH * (READER_ENTRY_K - READER_CHIP_K) + ((_rowH * READER_CHIP_K) max ([READER_K_SIZE] call FUNC(textH))) + _padY * (2 * READER_INSET + 2);
private _room = floor ((_h - _y) / _entryH) max 1;
private _more = (count _tabbed) - _room;
if (_more > 0) then {
    _tabbed resize (_room - 1 max 1);
};

{
    [_root, _x, [_lx, _y + _forEachIndex * _entryH, _listW, _entryH]] call FUNC(readerRow);
} forEach _tabbed;

if (_more > 0) then {
    [
        _root, [_lx + _side, _y + (count _tabbed) * _entryH + _padY, _listW - 2 * _side, _rowH],
        format ["%1 MORE - NARROW WITH THE FILTER OR A TAB", _total - count _tabbed], _dim, READER_K_SIZE, true, "left", true
    ] call FUNC(drawText);
};
