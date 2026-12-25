#include "script_component.hpp"
/*
 * Author: YonV
 * The threads the reader's list shows (FUNC(readerList) on the tablet,
 * FUNC(readerThreads) on a list host): the index rows on the picked net
 * (GVAR(readerNet); ALL hides what is muted), through the filter box
 * (GVAR(readerFilter): subject, report type, mailbox, a support asset's call
 * sign), one row per thread - the one with the most unread - then the picked
 * tab's (GVAR(readerTab)) rows, newest first. The tabs' counts are over the
 * rows before the tab.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * 0: The tabs, [key, word, count] each: ALL, OPEN, MINE, UNREAD <ARRAY>
 * 1: The picked tab's rows, newest first <ARRAY of HASHMAPs>
 *
 * Example:
 * ([] call tacbft_tacpad_fnc_readerThreadRows) params ["_tabs", "_rows"]
 *
 * Public: No
 */

private _index = missionNamespace getVariable [QEGVAR(messaging,index), []];
private _squadBox = format ["G:%1", groupId (group player)];

private _rows = _index select {
    _x isEqualType createHashMap
    && {if (GVAR(readerNet) == "ALL") then {
            // ALL hides what is muted - the same rule as the rail.
            ([_x getOrDefault ["boxId", ""], _x getOrDefault ["threadId", ""]] call EFUNC(messaging,netLevel)) isEqualTo 0
        } else {
            (_x getOrDefault ["boxId", ""]) in [format ["B:%1", GVAR(readerNet)], format ["G:%1", GVAR(readerNet)]]
            || {GVAR(readerNet) == "SQUAD" && {(_x getOrDefault ["boxId", ""]) == _squadBox}}
        }}
};

// THE FILTER: subject, report type and mailbox, which between them carry the
// type, the grid and the call sign the hint promises.
// A support asset's box is found by its call sign too (2026-11-01).
if (GVAR(readerFilter) isNotEqualTo "") then {
    private _needle = toLower GVAR(readerFilter);
    private _supportNames = !isNil QEFUNC(support,boxName);
    _rows = _rows select {
        private _t = [_x getOrDefault ["templateId", ""]] call EFUNC(messaging,template);
        private _box = _x getOrDefault ["boxId", ""];
        private _asset = "";
        if (_supportNames) then {_asset = [_box] call OPTFUNC(support,boxName)};
        private _hay = toLower format [
            "%1 %2 %3 %4 %5",
            _x getOrDefault ["subject", ""], _t getOrDefault ["short", ""],
            _t getOrDefault ["title", ""], _box, _asset
        ];
        (_hay find _needle) >= 0
    };
};

// ONE ROW PER THREAD. The index holds a row per thread PER MAILBOX; keep the
// one with the most unread on it.
private _byThread = createHashMap;
{
    private _id = _x getOrDefault ["threadId", ""];
    private _have = _byThread getOrDefault [_id, createHashMap];
    if (_have isEqualTo createHashMap
        || {(_x getOrDefault ["unread", 0]) > (_have getOrDefault ["unread", 0])}) then {
        _byThread set [_id, _x];
    };
} forEach _rows;
_rows = values _byThread;

private _uid = getPlayerUID player;
private _isOpen = {!((_this getOrDefault ["status", ""]) in ["CLOSED", "ABORTED"])};
private _isMine = {(_this getOrDefault ["claimedBy", ""]) == _uid};
private _isAck = {(_this getOrDefault ["unread", 0]) > 0};

private _tabbed = switch (GVAR(readerTab)) do {
    case "open": {_rows select {_x call _isOpen}};
    case "mine": {_rows select {_x call _isMine}};
    case "ack": {_rows select {_x call _isAck}};
    default {_rows};
};

private _tabs = [
    ["all", "ALL", count _rows],
    ["open", "OPEN", {_x call _isOpen} count _rows],
    ["mine", "MINE", {_x call _isMine} count _rows],
    // UNREAD, once ACK (O41, owner 2026-12-06).
    ["ack", "UNREAD", {_x call _isAck} count _rows]
];

// Newest first.
private _keyed = [];
{_keyed pushBack [_x getOrDefault ["lastActivity", 0], _forEachIndex]} forEach _tabbed;
_keyed sort false;

[_tabs, _keyed apply {_tabbed # (_x # 1)}]
