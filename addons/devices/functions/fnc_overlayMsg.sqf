#include "script_component.hpp"
/*
 * Author: YonV
 * The walking MSG page (docs/new/DESIGN_OS.md 7.1: "summary page, then drill
 * down, controlled with the arrow keys"; 16:7 and 3:5, read and quick replies):
 *
 *     MSG         and the tile's qualifier (FLASH, PRI, UNREAD, NO NEW)
 *     threads     newest first, one line each: precedence, subject, unread
 *                 count; the picked one marked and bold, unread ones in the
 *                 text colour, read ones dim
 *     the pick    its subject, status, precedence, replies, who claimed it,
 *                 how long ago, then its newest message one line per item
 *                 ("LINE - info", 9a) once the thread is fetched
 *
 * Up / Down move the pick (FUNC(overlayButton), GVAR(msgPick)); the list
 * scrolls to keep it in sight. Shift + right puts the pick's quick replies on
 * the keys, Shift + left takes them down (FUNC(msgReply), DESIGN_OS.md 9a);
 * the foot says so. Writing stays on the large
 * devices' reader.
 *
 * Arguments:
 * 0: The MSG tile [app, kicker, qualifier, ...] <ARRAY>
 * 1: Lines of text the page has room for <NUMBER>
 * 2: Slot, 0 or 1 (OVERLAY_SLOTS) <NUMBER>
 * 3: Text colour <ARRAY>
 * 4: Dim colour <ARRAY>
 * 5: A side panel asks for its list (FUNC(sideList)) <BOOL> (optional, default false)
 *
 * Return Value:
 * The page's lines, structured text; [] without messaging <ARRAY>; asked for
 * the list, FUNC(msgList)'s <HASHMAP>
 *
 * Example:
 * [_tile, 12, 0, _ink, _dim] call tacbft_devices_fnc_overlayMsg
 *
 * Public: No
 */

params [["_tile", [], [[]]], ["_room", 0, [0]], ["_slot", 0, [0]], ["_ink", [], [[]]], ["_dim", [], [[]]], ["_list", false, [false]]];

// A side panel's list, layout A (FUNC(sideList)).
if (_list) exitWith {[_tile, _slot] call FUNC(msgList)};

// Without messaging, the tile (FUNC(overlayPage)).
if (isNil QEGVAR(messaging,index)) exitWith {[]};

private _fnc_hex = {[_this] call EFUNC(tacpad,hexOf)};
private _fnc_safe = {[_this] call EFUNC(tacpad,xmlSafe)};
_tile params ["", ["_kicker", "", [""]], ["_qualifier", "", [""]]];

private _threads = [] call FUNC(msgThreads);
private _count = count _threads;

private _lines = [
    format ["<t font='RobotoCondensedBold' color='%1'>%2</t>  <t color='%3'>%4</t>", _ink call _fnc_hex, _kicker call _fnc_safe, _dim call _fnc_hex, _qualifier call _fnc_safe]
];
if (_count isEqualTo 0) exitWith {
    _lines pushBack format ["<t color='%1'>%2</t>", _dim call _fnc_hex, MSG_PAGE_EMPTY];
    _lines
};

private _pick = ((GVAR(msgPick) param [_slot, 0]) max 0) min (_count - 1);
GVAR(msgPick) set [_slot, _pick];

// The pick's newest message, one line per item ("LINE - info", DESIGN_OS.md
// 9a), when its thread is fetched (Shift + right fetches it, FUNC(msgReply)).
// The page never fetches on its own: a fetch marks the thread read.
private _body = [];
private _cached = (missionNamespace getVariable [QEGVAR(messaging,cache), createHashMap]) getOrDefault [(_threads # _pick) getOrDefault ["threadId", ""], []];
private _newest = (_cached param [1, []]) param [count (_cached param [1, []]) - 1, createHashMap];
if (count _newest > 0 && {!isNil QEFUNC(messaging,render)}) then {
    _body = ([_newest getOrDefault ["templateId", ""], _newest getOrDefault ["payload", []], false, true] call EFUNC(messaging,render)) splitString endl;
    _body = _body select [0, MSG_PAGE_BODY_LINES];
};

// The list takes what the header, the pick's lines and its message leave, at
// least one.
private _shown = (_room - 1 - MSG_PAGE_DETAIL_LINES - count _body) max 1;
private _first = ((_pick - floor (_shown / 2)) max 0) min ((_count - _shown) max 0);
for "_i" from _first to ((_first + _shown - 1) min (_count - 1)) do {
    private _row = _threads # _i;
    private _unread = _row getOrDefault ["unread", 0];
    private _colour = [_dim, _ink] select (_unread > 0 || _i isEqualTo _pick);
    private _text = format ["%1%2  %3%4",
        [MSG_PAGE_GAP, MSG_PAGE_MARK] select (_i isEqualTo _pick),
        toUpper (_row getOrDefault ["priority", ""]),
        toUpper (_row getOrDefault ["subject", ""]),
        ["", format ["  (%1)", _unread]] select (_unread > 0)
    ];
    _lines pushBack format ["<t align='left' font='%1' color='%2'>%3</t>",
        [FONT_MONO, FONT_MONO_BOLD] select (_i isEqualTo _pick), _colour call _fnc_hex, _text call _fnc_safe];
};

// The pick, drilled down.
private _row = _threads # _pick;
private _facts = [
    toUpper (_row getOrDefault ["status", ""]),
    toUpper (_row getOrDefault ["priority", ""]),
    format [MSG_PAGE_REPLIES, _row getOrDefault ["replies", 0]]
];
private _claimed = _row getOrDefault ["claimedBy", ""];
private _age = CBA_missionTime - (_row getOrDefault ["lastActivity", CBA_missionTime]);
private _ago = if (isNil QEFUNC(bft,ageText)) then {format ["%1s", round _age]} else {[_age] call EFUNC(bft,ageText)};
_lines append [
    "",
    format ["<t align='left' color='%1'>%2</t>", _ink call _fnc_hex, toUpper (_row getOrDefault ["subject", ""]) call _fnc_safe],
    format ["<t align='left' color='%1'>%2</t>", _dim call _fnc_hex, (_facts joinString MSG_PAGE_SEPARATOR) call _fnc_safe],
    format ["<t align='left' color='%1'>%2</t>", _dim call _fnc_hex, ([format [MSG_PAGE_AGO, _ago], format [MSG_PAGE_CLAIMED, toUpper _claimed, _ago]] select (_claimed isNotEqualTo "")) call _fnc_safe]
];
_lines append (_body apply {format ["<t align='left' font='%1' color='%2'>%3</t>", FONT_MONO, _ink call _fnc_hex, _x call _fnc_safe]});
_lines pushBack format ["<t align='left' color='%1'>%2%3</t>", _dim call _fnc_hex, format [PAGE_MARK, _pick + 1, _count], MSG_PAGE_REPLY_HINT];
_lines
