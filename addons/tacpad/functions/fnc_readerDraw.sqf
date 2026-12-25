#include "script_component.hpp"
/*
 * Author: YonV
 * Draws the reader - handoff 1a, three panes: the nets and roster rail
 * (FUNC(readerRail)), the thread list (FUNC(readerList)), and the right pane,
 * which is the opened thread (FUNC(readerThreadView)), the net as one
 * conversation (FUNC(readerNetView)) or the composer (FUNC(composePane)).
 * Called once on open and again on every selection, so it is the whole screen
 * every time rather than a set of partial updates that can disagree.
 *
 * Laid out in fractions of the reader's own rectangle, which is a fraction of
 * the host - the vanilla map's safe zone in native mode, the device screen in
 * tablet mode - so the same layout serves both. A list host (HOST_LIST: the
 * ATAK phones, the BMS handheld's big screen) gets the same reader laid out for
 * its short, wide screen (FUNC(readerPhone)).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_tacpad_fnc_readerDraw
 *
 * Public: No
 */

private _display = uiNamespace getVariable [QGVAR(reader), displayNull];
if (isNull _display) exitWith {};

private _shell = _display displayCtrl IDC_RD_ROOT;
if (isNull _shell) exitWith {};

// THE CONTENT IS ITS OWN GROUP, thrown away whole and rebuilt - a group has an
// idc and no opinion about creation order.
private _old = _shell controlsGroupCtrl IDC_RD_CONTENT;
// THE CARD'S SCROLL SURVIVES THE REBUILD (user, 2026-11-05: "in messaging it
// likes to return to the top, a pain if you are filling in lines at the
// bottom"): every tick, marker and drop-down redraws the whole screen, so the
// card body's place is kept here, with the card it belongs to, and
// FUNC(composeCard) puts it back.
if (!isNull _old) then {
    private _card = _old controlsGroupCtrl IDC_RD_CARD_BODY;
    if (!isNull _card) then {
        GVAR(composeScroll) = [GVAR(composeTemplate), GVAR(composeThread), (ctrlScrollValues _card) select 0];
    };
    private _roster = _old controlsGroupCtrl IDC_RD_ROSTER;
    if (!isNull _roster) then {GVAR(readerRosterScroll) = (ctrlScrollValues _roster) select 0};
    // On a list host the third column is the scrolled group: its place is
    // kept with the view it belongs to (FUNC(readerPhone)).
    if (HOST_LIST) then {
        _display setVariable [QGVAR(listScroll), [[GVAR(composeOn), GVAR(composePick), GVAR(composeToPick), GVAR(composeTemplate), GVAR(composeThread), GVAR(readerThread), GVAR(readerNet)], (ctrlScrollValues _old) select 0]];
    };
    ctrlDelete _old;
};
ctrlDelete (_shell controlsGroupCtrl IDC_RD_PANE_HEAD);

([] call FUNC(theme)) params ["", "_ink"];
private _dim = ["dim"] call FUNC(theme);

// The window first: it is wider while a message is written (FUNC(readerGround)).
([_shell] call FUNC(readerGround)) params ["_baseW", "_paneRailW"];
private _pos = ctrlPosition _shell;
private _w = _pos # 2;
private _h = _pos # 3;
private _pad = PAD * HOST_W;
private _padY = PAD * HOST_H;
private _rowH = ROW_H * GVAR(textScale) * GVAR(uiScale) * HOST_H;

// A LIST HOST (HOST_LIST: the ATAK phones, the BMS handheld's big screen) has
// its own layout for its short, wide screen: FUNC(readerPhone).
if (HOST_LIST) exitWith {[_shell] call FUNC(readerPhone)};

// MAP FIRST'S WIDE PANE (docs/new/PLAN_ATAK_STYLE.md step 13): a header band
// with NEW over the list and the thread, and the nets column left of them, kept
// open (user, 2026-12-20: "add the nets here"; it was a NET drop-down).
private _paneMode = (uiNamespace getVariable [QGVAR(paneHandler), {}]) isNotEqualTo {};
private _headH = 0;
if (_paneMode) then {
    // The buttons' height, and the inset above and under them (user, 2026-12-13:
    // "to narrow needs to be taller" - the inset was taken out of the button).
    _headH = ([READER_BTN_SIZE] call FUNC(textH)) + (3 + 2 * READER_INSET) * _padY;
    private _head = _display ctrlCreate [QGVAR(panel), IDC_RD_PANE_HEAD, _shell];
    _head ctrlSetPosition [0, 0, _w, _headH];
    _head ctrlCommit 0;
    // NEW (in CLASSIC it sits by the filter - FUNC(readerList)).
    private _newRect = [READER_INSET * _pad, READER_INSET * _padY, _baseW * READER_LIST_W * READER_PANE_NEW_K, _headH - 2 * READER_INSET * _padY];
    [_head, _newRect, ["accent"] call FUNC(theme)] call FUNC(drawFill);
    [_head, _newRect, "NEW", ["ground"] call FUNC(theme), READER_BTN_SIZE, true, "center"] call FUNC(drawText);
    [_head, _newRect, {["", "", false] call FUNC(composeOpen)}] call FUNC(drawHit);
    [_head, [0, _headH - RULE_THICK * pixelH, _w, RULE_THICK * pixelH], _dim] call FUNC(drawFill);
};
_h = _h - _headH;

private _content = _display ctrlCreate [QGVAR(panel), IDC_RD_CONTENT, _shell];
_content ctrlSetPosition [0, _headH, _w, _h];
_content ctrlCommit 0;

// Everything below draws into the content group rather than the shell, so the
// frame and the ground survive a redraw untouched.
private _root = _content;

private _ruleW = RULE_THICK * pixelW;
private _railW = [_w * READER_RAIL_W, _paneRailW] select _paneMode;
// The list wider on the tablet (user, 2026-12-20: "make wider").
private _listW = _baseW * ([READER_LIST_W, READER_PANE_LIST_W] select _paneMode);
private _lx = [_railW + _ruleW, 0] select (_railW isEqualTo 0);
private _detailX = _lx + _listW + _ruleW;
// One pad short of the edge, as the compose pane has always been laid out
// against.
private _detailW = _w - _detailX - _pad;

// The nets; on the tablet the contacts are under the list, not in the column.
if (_railW > 0) then {
    [_root, _railW, _h, !_paneMode] call FUNC(readerRail);
    [_root, [_railW, 0, _ruleW, _h], _dim] call FUNC(drawFill);
};
// The traffic, and in MAP FIRST the contacts under it (FUNC(readerRoster)).
private _listH = _h * ([1, READER_LIST_SHARE] select _paneMode);
[_root, _lx, _listW, _listH] call FUNC(readerList);
if (_paneMode) then {
    [_root, [_lx, _listH, _listW, RULE_THICK * pixelH], _dim] call FUNC(drawFill);
    private _rosterY = _listH + READER_INSET * _padY;
    [_root, [_lx, _rosterY, _listW, _h - _rosterY]] call FUNC(readerRoster);
};
[_root, [_lx + _listW, 0, _ruleW, _h], _dim] call FUNC(drawFill);

// CLOSE, top-right of the window, on every view (user, 2026-09-05), and the
// FLASH banner back on top of the redraw. DRAWN LAST, AFTER THE VIEW - a label
// drawn across a button AFTER the button is a hole in it (FUNC(drawHit)) - so
// this is a block each branch below ends on.
private _fnc_finish = {
    private _closeH = ([READER_BTN_SIZE] call FUNC(textH)) + 3 * _padY;
    private _closeW = _detailW * READER_HEAD_BTN_W;
    private _closeX = _detailX + _detailW - _closeW - READER_INSET * _pad;
    private _closeY = READER_INSET * _padY;
    [_root, [_closeX, _closeY, _closeW, _closeH], _ink, RULE_THIN] call FUNC(drawFrame);
    [_root, [_closeX, _closeY, _closeW, _closeH], "CLOSE", _ink, READER_BTN_SIZE, true, "center"] call FUNC(drawText);
    // FUNC(readerClose), not closeDisplay: inside the tablet the reader's
    // display is the device dialog, and closing that closes the tablet.
    [_root, [_closeX, _closeY, _closeW, _closeH], {
        [] call FUNC(readerClose);
    }] call FUNC(drawHit);

    [] call FUNC(readerFlash);
};

// ============================================================== the detail ==
private _input = _display displayCtrl IDC_RD_INPUT;

// COMPOSING IS A STATE OF THIS PANE. NEW and + TEMPLATE switch what the right
// third of the screen is showing; the nets, the list and the thread you are
// answering all stay on screen while you write.
if (GVAR(composeOn)) exitWith {
    [[_detailX, _detailW]] call FUNC(composePane);
    [] call _fnc_finish;
};

// A NET IS A CONVERSATION, NOT A FOLDER OF THEM. With no single thread picked,
// the pane shows the whole net in the order it was said.
if (GVAR(readerThread) == "") exitWith {
    // The reply box is a child of the content group, so a rebuilt group has
    // already taken it away; parked here only if one somehow survives.
    if (!isNull _input) then {
        _input ctrlSetPosition [0, 0, 0, 0];
        _input ctrlCommit 0;
    };

    // ALL is a VIEW - every box at once - so it asks for "" and gets the whole
    // stream. The name-to-box rule lives in FUNC(netBox).
    private _boxId = [GVAR(readerNet)] call FUNC(netBox);
    ([_boxId] call EFUNC(messaging,netStream)) params ["_stream", "_pending"];

    [_stream, _pending, [_detailX, _detailW]] call FUNC(readerNetView);
    [] call _fnc_finish;
};

private _cached = (missionNamespace getVariable [QEGVAR(messaging,cache), createHashMap]) getOrDefault [GVAR(readerThread), []];
if (_cached isEqualTo []) exitWith {
    if (!isNull _input) then {
        _input ctrlSetPosition [0, 0, 0, 0];
        _input ctrlCommit 0;
    };
    [_root, [_detailX, _h * 0.45, _detailW, _rowH], "FETCHING...", _dim, READER_K_SIZE, true, "center", true] call FUNC(drawText);
    [] call _fnc_finish;
};

_cached params ["_thread", "_messages"];
[_thread, _messages, [_detailX, _detailW]] call FUNC(readerThreadView);
[] call _fnc_finish;
