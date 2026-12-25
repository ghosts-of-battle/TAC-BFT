#include "script_component.hpp"
/*
 * Author: YonV
 * Who a mailbox delivers to right now. Membership is derived every time rather
 * than stored, because a player changes group mid-mission and a stored member
 * list would still be mailing their old squad an hour later.
 *
 * A shared mailbox delivers to its subscribers only. That is not an oversight - it is what a
 * filing box is. The report is filed and shows up in the index of everyone who
 * can see that box; it does not ring a phone - except the phones of the men
 * who subscribed to that net (user, 2026-12-24; FUNC(subscribe), FUNC(srvSubs)).
 *
 * Arguments:
 * 0: Box id <STRING>
 *
 * Return Value:
 * Players to deliver to <ARRAY>
 *
 * Example:
 * private _who = ["G:Alpha 1-2"] call tacbft_messaging_fnc_srvMembers
 *
 * Public: No
 */

params [["_boxId", "", [""]]];

private _prefix = _boxId select [0, 2];
private _rest = _boxId select [2];

switch (_prefix) do {
    case "P:": {
        allPlayers select {alive _x && {getPlayerUID _x == _rest}}
    };
    case "G:": {
        allPlayers select {alive _x && {groupId (group _x) == _rest}}
    };
    default {
        // Explicit uids can still be added to a shared box by a mission script.
        // No roles (user, 2026-12-20: "there are no roles in bft").
        private _box = GVAR(boxes) getOrDefault [_boxId, createHashMap];
        private _uids = _box getOrDefault ["uids", []];
        // AND ITS SUBSCRIBERS (user, 2026-12-24: "I need people to subscribe to
        // channels"; FUNC(srvSubs)): they get the message itself, and with it
        // the notification. Everyone else still gets the quiet row.
        private _net = [toUpper _rest, ""] select (_prefix isNotEqualTo "B:");

        allPlayers select {alive _x && {getPlayerUID _x in _uids || {_net in (GVAR(subs) getOrDefault [getPlayerUID _x, []])}}}
    };
};
