#include "script_component.hpp"
/*
 * Author: YonV
 * The MSG page as a side panel's list (layout A, FUNC(sideDraw)): a thread an
 * item - subject and precedence, then status, who claimed it and how long ago,
 * and its unread count - newest first, unread ones bold, read ones dim, the
 * pick outlined (Shift + up / down, FUNC(overlayPageKey); on two devices up /
 * down, FUNC(sideKey)). The detail is the pick in full, DEEPER on two
 * devices: precedence and status, subject, unread or replies,
 * then its newest message a line an item once fetched (Shift + right,
 * FUNC(msgReply)), who claimed it, how long ago.
 *
 * Arguments:
 * 0: The MSG tile [app, kicker, qualifier, ...] <ARRAY>
 * 1: Slot the page is on <NUMBER>
 *
 * Return Value:
 * The list <HASHMAP>, empty without messaging <HASHMAP>
 *
 * Example:
 * private _list = [_tile, 0] call tacbft_devices_fnc_msgList
 *
 * Public: No
 */

params [["_tile", [], [[]]], ["_slot", 0, [0]]];

if (isNil QEGVAR(messaging,index)) exitWith {createHashMap};
_tile params ["", ["_kicker", "", [""]], ["_qualifier", "", [""]]];
private _threads = [] call FUNC(msgThreads);
private _count = count _threads;
private _fnc_ago = {
    params ["_row"];
    private _age = CBA_missionTime - (_row getOrDefault ["lastActivity", CBA_missionTime]);
    if (isNil QEFUNC(bft,ageText)) then {format ["%1s", round _age]} else {[_age] call EFUNC(bft,ageText)}
};

if (_count isEqualTo 0) exitWith {
    createHashMapFromArray [
        ["head", [_kicker, _qualifier, "0"]],
        ["rows", [[SIDE_ROW_PAIR, MSG_PAGE_EMPTY, "", []]]],
        ["pick", -1],
        ["foot", ""]
    ]
};

private _pick = ((GVAR(msgPick) param [_slot, 0]) max 0) min (_count - 1);
GVAR(msgPick) set [_slot, _pick];

private _rows = _threads apply {
    private _unread = _x getOrDefault ["unread", 0];
    private _claimed = _x getOrDefault ["claimedBy", ""];
    [SIDE_ROW_ITEM,
        toUpper (_x getOrDefault ["subject", ""]),
        toUpper (_x getOrDefault ["priority", ""]),
        ([toUpper (_x getOrDefault ["status", ""]), toUpper _claimed, [_x] call _fnc_ago] select {_x isNotEqualTo ""}) joinString SIDE_SEP,
        ["", format [SIDE_NEW, _unread]] select (_unread > 0),
        [],
        _unread isEqualTo 0,
        _unread > 0]
};

// The pick in full, for DEEPER on two devices (FUNC(sideKey)).
private _row = _threads # _pick;
private _unread = _row getOrDefault ["unread", 0];
private _replies = _row getOrDefault ["replies", 0];
private _detailRows = [];
private _cached = (missionNamespace getVariable [QEGVAR(messaging,cache), createHashMap]) getOrDefault [_row getOrDefault ["threadId", ""], []];
private _newest = (_cached param [1, []]) param [count (_cached param [1, []]) - 1, createHashMap];
if (count _newest > 0 && {!isNil QEFUNC(messaging,render)}) then {
    // No NEWEST heading (user, 2026-12-24: "I'm not sure if you need the word
    // newest"): the lines follow the pick at once.
    {
        // "LINE - info" (DESIGN_OS.md 9a): the line's name, then what it says.
        private _at = _x find SIDE_SEP;
        if (_at > 0) then {
            _detailRows pushBack [SIDE_ROW_PAIR, _x select [0, _at], _x select [_at + count SIDE_SEP], []];
        } else {
            _detailRows pushBack [SIDE_ROW_PAIR, "", _x, []];
        };
    } forEach (([_newest getOrDefault ["templateId", ""], _newest getOrDefault ["payload", []], false, true] call EFUNC(messaging,render)) splitString endl);
};
private _claimed = _row getOrDefault ["claimedBy", ""];
if (_claimed isNotEqualTo "") then {_detailRows pushBack [SIDE_ROW_PAIR, SIDE_CLAIMED, toUpper _claimed, []]};
_detailRows pushBack [SIDE_ROW_PAIR, SIDE_REPLIES, str _replies, []];
_detailRows pushBack [SIDE_ROW_PAIR, SIDE_LAST, [_row] call _fnc_ago, []];

createHashMapFromArray [
    ["head", [_kicker, _qualifier, str _count]],
    ["rows", _rows],
    ["pick", _pick],
    ["foot", SIDE_FOOT_MSG],
    ["detail", createHashMapFromArray [
        ["head", [SIDE_THREAD, "", format [SIDE_POS, _pick + 1, _count]]],
        ["big", [
            ([toUpper (_row getOrDefault ["priority", ""]), toUpper (_row getOrDefault ["status", ""])] select {_x isNotEqualTo ""}) joinString SIDE_SEP,
            toUpper (_row getOrDefault ["subject", ""]),
            [format [MSG_PAGE_REPLIES, _replies], format [SIDE_NEW, _unread]] select (_unread > 0),
            []
        ]],
        ["rows", _detailRows]
    ]]
]
