#include "script_component.hpp"
/*
 * Author: YonV
 * The template picker, drawn into the compose pane: the deck as cards, two up,
 * with what each one will ask you for.
 *
 * CARDS, NOT A LIST OF NAMES. "CASEVAC" and "CONTACT REPORT" are not choices a
 * player can weigh from the words alone under contact - the card says what it
 * is for and how much of it there is to fill in, which is the whole of the
 * decision.
 *
 * A REPLY IS OFFERED ONLY WHAT THE THREAD WILL TAKE. The list comes off the
 * engine's own legality check, so the picker can never show a report the server
 * would refuse - the thread's state (allowedFrom) and, where the cached thread
 * says who issued and who claimed it, the registry's senderMustBe: WILCO, ON
 * TASK and CANTCO are the assignee's, CLOSE the issuer's. In a support
 * thread (FUNC(threadLegal), 2026-11-02) the asset's own cards are offered
 * to its issuer as a new task there, and the asset's words to nobody.
 *
 * A REPLY WITH NOTHING TO FILL IN IS A TILE, NOT A FORM (the handoff's 1b):
 * ROGER, WILCO and ON TASK send on the one press and move the thread. The
 * rest - CANTCO, MESSAGE, CLOSE - open their card as before.
 *
 * Arguments:
 * 0: [x, width, top y] of the pane, in the content group's own coordinates <ARRAY>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [["_pane", [0, 0, 0], [[]], 3]];

_pane params ["_dx", "_dw", "_top"];

private _display = uiNamespace getVariable [QGVAR(reader), displayNull];
if (isNull _display) exitWith {};

private _root = (_display displayCtrl IDC_RD_ROOT) controlsGroupCtrl IDC_RD_CONTENT;
if (isNull _root) exitWith {};

([] call FUNC(theme)) params ["_ground", "_ink", "_accent", "_line"];

private _h = (ctrlPosition _root) # 3;
private _pad = PAD * HOST_W;
private _padY = PAD * HOST_H;
private _rowH = ROW_H * GVAR(textScale) * GVAR(uiScale) * HOST_H;
private _mute = [_ink # 0, _ink # 1, _ink # 2, 0.62];
private _dim = [_ink # 0, _ink # 1, _ink # 2, 0.42];
// A LIST HOST (HOST_LIST, the ATAK's pane): one card a row, full width - its
// tag and name, then what it asks for - the picked one outlined; headings at
// least a list row.
private _list = HOST_LIST;
if (_list) then {_rowH = _rowH max LIST_ROW_ONE};
private _cols = [PICK_COLS, 1] select _list;

private _threadId = GVAR(composeThread);

// In a thread, FUNC(threadLegal) (2026-11-02): its replies, and in an asset's
// thread its own cards to the issuer - a new CAS REQUEST, a NEXT LIFT.
private _thread = createHashMap;
private _ids = if (_threadId isEqualTo "") then {
    ["root"] call EFUNC(messaging,templateIds)
} else {
    private _cached = (missionNamespace getVariable [QEGVAR(messaging,cache), createHashMap]) getOrDefault [_threadId, []];
    if (_cached isNotEqualTo []) then {_thread = _cached # 0};
    [_threadId] call FUNC(threadLegal)
};

// THE SENDER RULE, as the server reads it (EFUNC(messaging,srvThreadFor)): an
// unclaimed thread may be answered by anyone it reached, and a thread whose
// issuer this copy does not know is left for the server to decide.
if (_threadId isNotEqualTo "") then {
    private _uid = getPlayerUID player;
    private _issuer = _thread getOrDefault ["issuerUid", ""];
    private _claimed = _thread getOrDefault ["claimedBy", ""];
    _ids = _ids select {
        switch (([_x] call EFUNC(messaging,template)) getOrDefault ["senderMustBe", "any"]) do {
            case "issuer": {_issuer in ["", _uid]};
            case "assignee": {_claimed in ["", _uid]};
            default {true};
        }
    };
};

// The deck scrolls. It is fifteen cards and counting, and a picker that only
// shows what fits is a picker that hides half the deck.
private _bodyW = _dw - 2 * _pad;
private _bodyH = _h - _top - _padY * 2;

private _body = _display ctrlCreate [QGVAR(body), -1, _root];
_body ctrlSetPosition [_dx + _pad, _top, _bodyW, _bodyH];
_body ctrlSetBackgroundColor [0, 0, 0, 0];
_body ctrlCommit 0;

// The scrollbar owns the right edge of a scrolling group, so the cards stop
// short of it rather than being clipped in half by it.
private _scrollW = [] call FUNC(scrollW);
private _colW = (_bodyW - _scrollW - _pad * (_cols - 1)) / _cols;
// The tag and the title on one line, what there is to fill in under them.
private _headH = ([CARD_TAG_SIZE] call FUNC(textH)) + 2 * _padY;
private _cardH = _headH + ([TEXT_BODY] call FUNC(textH)) + 3 * _padY;

// NO PLAIN-MESSAGE CARDS. The plain box is the composer's DEFAULT state -
// asked in red: "is not the default a plain text message window" - so the
// picker offers only the forms. The way back to plain is the REMOVE button,
// which is already there whenever a template is on.
// A TEMPLATE ONLY A LEADER MAY SEND IS NOT OFFERED TO ANYONE ELSE. The server
// refuses it anyway (senderMustBe, FUNC(srvThreadFor)); hiding it here is so a
// rifleman does not fill in a METT-TC and learn at SEND that it was not his.
private _isLeader = leader group player isEqualTo player;
_ids = _ids select {
    ((([_x] call EFUNC(messaging,template)) getOrDefault ["senderMustBe", "any"]) isNotEqualTo "leader") || _isLeader
};
private _cards = (_ids select {_x isNotEqualTo "freetext"}) apply {[_x, [_x] call EFUNC(messaging,template)]};

// ------------------------------------------------------------ one-tap tiles --
private _tiles = [];
if (_threadId isNotEqualTo "") then {
    _tiles = _cards select {((_x # 1) getOrDefault ["order", []]) isEqualTo []};
    _cards = _cards select {((_x # 1) getOrDefault ["order", []]) isNotEqualTo []};
};

private _tileY = [_body, _tiles, _bodyW - _scrollW] call FUNC(composeTiles);

private _tagH = ([CARD_TAG_SIZE] call FUNC(textH)) + _padY;

// Under headings (user, 2026-12-13: "where are all the templates"), PICK_GROUPS'
// order; what is in none of them comes last.
private _grouped = [];
private _left = +(_cards apply {_x # 0});
{
    _x params ["_word", "_members"];
    private _in = _members select {_x in _left};
    _left = _left - _in;
    if (_in isNotEqualTo []) then {_grouped pushBack [_word, _in]};
} forEach PICK_GROUPS;
if (_left isNotEqualTo []) then {_grouped pushBack [PICK_OTHER, _left]};

private _places = [];
private _cardY = _tileY;
{
    _x params ["_word", "_in"];
    if (count _grouped > 1) then {
        [_body, [0, _cardY, _bodyW - _scrollW, _rowH], _word, _mute, TEXT_LABEL, true, "left", true] call FUNC(drawText);
        _cardY = _cardY + _rowH + _padY;
    };
    {
        _places pushBack [_x, (_forEachIndex % _cols) * (_colW + _pad), _cardY + floor (_forEachIndex / _cols) * (_cardH + _padY)];
    } forEach _in;
    _cardY = _cardY + ceil ((count _in) / _cols) * (_cardH + _padY) + _padY;
} forEach _grouped;

{
    _x params ["_id", "_cx", "_cy"];
    private _t = [_id] call EFUNC(messaging,template);

    private _on = _id isEqualTo GVAR(composeTemplate);
    private _fields = count (_t getOrDefault ["order", []]);
    private _flash = (_t getOrDefault ["priority", "normal"]) isEqualTo CARD_PRIORITY_HIGH;

    if (_on) then {
        [_body, [_cx, _cy, _colW, _cardH], [_accent # 0, _accent # 1, _accent # 2, 0.12]] call FUNC(drawFill);
    };
    [_body, [_cx, _cy, _colW, _cardH], ([_line, _accent] select _on), ([RULE_THIN, RULE_THICK] select _on)] call FUNC(drawFrame);

    // The tag: what the report is called on the net, in the card header's
    // box - ink, or the accent when sending it makes somebody's screen go red.
    private _short = toUpper (_t getOrDefault ["short", _id]);
    private _tagW = (([_short, true] call FUNC(textWidth)) + _pad) min (_colW * CARD_TAG_MAX_W * 2);
    private _tagY = _cy + _padY + (_headH - _tagH) * 0.5;
    [_body, [_cx + _pad, _tagY, _tagW, _tagH], [_ink, _accent] select _flash] call FUNC(drawFill);
    [_body, [_cx + _pad, _tagY, _tagW, _tagH], _short, _ground, CARD_TAG_SIZE, true, "center"] call FUNC(drawText);

    [
        _body, [_cx + _tagW + 2 * _pad, _cy + _padY, _colW - _tagW - 3 * _pad, _headH],
        _t getOrDefault ["title", _id],
        _ink, TEXT_TITLE, true
    ] call FUNC(drawText);

    [
        _body, [_cx + _pad, _cy + _padY + _headH, _colW - 2 * _pad, _cardH - _headH - 2 * _padY],
        [format ["%1 fields to fill", _fields], "Nothing to fill in - one press"] select (_fields isEqualTo 0),
        _mute, TEXT_BODY
    ] call FUNC(drawText);

    private _hit = [_body, [_cx, _cy, _colW, _cardH], {
        params ["_ctrl"];
        private _picked = _ctrl getVariable [QGVAR(pick), ""];
        // A FRAGO opens the thread's order (FUNC(composeFrago)); a support
        // request in a report opens with its asset and the report's point
        // (FUNC(starterInReport)) - 2026-11-09.
        if (GVAR(composeThread) isNotEqualTo "" && _picked isEqualTo FRAGO_ID) exitWith {
            [] call FUNC(composeHarvest);
            [GVAR(composeThread)] call FUNC(composeFrago);
        };
        private _host = ((missionNamespace getVariable [QEGVAR(messaging,cache), createHashMap]) getOrDefault [GVAR(composeThread), []]) param [0, createHashMap];
        private _hostAsset = ((_host getOrDefault ["boxes", []]) findIf {
            _x isEqualType "" && {(toUpper (_x select [0, count SUPPORT_BOX_PREFIX])) isEqualTo SUPPORT_BOX_PREFIX}
        }) >= 0;
        if (GVAR(composeThread) isNotEqualTo "" && !_hostAsset && (_host getOrDefault ["rootTemplateId", ""]) in REPORT_HOSTS && _picked in REPORT_STARTERS) exitWith {
            [GVAR(composeThread), _picked] call FUNC(starterInReport);
        };
        GVAR(composeTemplate) = _picked;
        GVAR(composeFrago) = [];
        GVAR(composeShortOn) = [] call FUNC(composeShortDefault);
        GVAR(composePick) = false;
        // Opened on a point (a marker's TEMPLATE): the card's location line
        // takes it, shown as its grid.
        if (GVAR(composeAt) isNotEqualTo []) then {
            private _anchor = ([_picked] call EFUNC(messaging,template)) getOrDefault ["anchor", ""];
            if (_anchor isNotEqualTo "") then {
                GVAR(composeValues) set [_anchor, GVAR(composeAt)];
                GVAR(composeGridText) set [_anchor, mapGridPosition GVAR(composeAt)];
            };
        };
        GVAR(composeMarker) = "";
        GVAR(composePin) = [];
        GVAR(composePinPick) = false;
        {[] call FUNC(readerDraw)} call CBA_fnc_execNextFrame;
    }] call FUNC(drawHit);
    _hit setVariable [QGVAR(pick), _id];
} forEach _places;

// Under the cards, never over them: with no legal report the deck is one card
// long - PLAIN MESSAGE - and this says why.
if (_ids isEqualTo []) then {
    [
        _body, [0, _cardY + _padY, _bodyW - _scrollW, _rowH],
        "NO REPORT CAN BE SENT INTO THIS THREAD", _dim, TEXT_TITLE
    ] call FUNC(drawText);
};
