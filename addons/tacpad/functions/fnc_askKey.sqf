#include "script_component.hpp"
/*
 * Author: YonV
 * A device key pressed while the walking view shows a question (user,
 * 2026-11-06: "the 6-9 are for fast replys with out opening the tablet"):
 * F1-F4 (numpad 1-4) pick the answer on that key of the page; on a two-answer
 * question LEFT picks the first (yes), RIGHT the second (no); Shift + up /
 * down (ASK_KEY_PAGE_UP / DOWN) page back and on. From
 * tacbft_devices_fnc_overlayButton and tacbft_devices_fnc_replyPage.
 *
 * - An answer with nothing to fill is filed into the thread in that press, as
 *   the tablet's quick tile files it (EFUNC(messaging,submit)); the strip reads
 *   SENT until the answer comes back and takes the question down
 *   (FUNC(askTraffic)), or until the next question.
 * - One with a line to fill (BDA, DESTINATION) opens in the composer on the
 *   thread; a new task in the thread (CAS, LIFT) the same way
 *   (FUNC(taskInThread)) - the tablet is the only place to type.
 * - ADJUST's direction opens the distance pick; BACK closes it.
 * - A crew's question is filed as the `prompt` card (or its own card - SHOT,
 *   IN) into the request's thread.
 * - A local choice runs its code (FUNC(askChoice)).
 * - A thread's replies (FUNC(askThread)) come down after one.
 *
 * Arguments:
 * 0: Key, 0-5 in printed order F1 F2 F3 F4 LEFT RIGHT, or ASK_KEY_PAGE_UP /
 *    ASK_KEY_PAGE_DOWN <NUMBER>
 *
 * Return Value:
 * Handled - the key is consumed <BOOL>
 *
 * Example:
 * [0] call tacbft_tacpad_fnc_askKey
 *
 * Public: No
 */

params [["_key", -1, [0]]];

([] call FUNC(askCurrent)) params ["_id", "_ask"];
if (_id isEqualTo "") exitWith {false};
private _items = [_id, _ask] call FUNC(askItems);
if (_items isEqualTo []) exitWith {false};

// A YES / NO QUESTION IS ON LEFT / RIGHT (user, 2026-12-06): with two answers
// LEFT picks the first, RIGHT the second.
private _yesNo = (count _items) isEqualTo ASK_YES_NO;
// SHIFT + UP / DOWN PAGE (owner, 2026-12-06: "key bind and up down to page
// the quick replies") - only with more than one page. Left / right on a
// question that is not a yes / no are the player's own keys (the workspace).
private _pages = ceil ((count _items) / ASK_KEYS) max 1;
if (_key in [ASK_KEY_PAGE_UP, ASK_KEY_PAGE_DOWN]) exitWith {
    if (_pages < 2) exitWith {false};
    GVAR(askPage) = ((GVAR(askPage) + ([-1, 1] select (_key isEqualTo ASK_KEY_PAGE_DOWN))) + _pages) mod _pages;
    [] call FUNC(askChanged);
    true
};
if (_key >= ASK_KEYS && !_yesNo) exitWith {false};

// An empty key on the page is still the strip's: a press there must not
// fall through to the voice key it is bound to under the strip.
private _index = [GVAR(askPage) * ASK_KEYS + _key, _key - ASK_KEYS] select (_yesNo && _key >= ASK_KEYS);
private _item = _items param [_index, []];
if (_item isEqualTo []) exitWith {true};
_item params ["_word", "_act", "_cardId", "_payload"];

switch (_act) do {
    case ASK_LOCAL_ACT: {
        private _code = _ask getOrDefault ["code", {}];
        private _args = _ask getOrDefault ["args", []];
        GVAR(asks) deleteAt _id;
        [_index, _word, _args] call _code;
    };
    case QUICK_PICK: {
        GVAR(askPick) = [_id, _payload param [0, ""]];
        GVAR(askPage) = 0;
    };
    case QUICK_BACK: {
        GVAR(askPick) = [];
        GVAR(askPage) = 0;
    };
    case QUICK_OPEN: {
        [_id, _cardId] call FUNC(composeOpen);
    };
    case QUICK_TASK: {
        [_id, _cardId] call FUNC(taskInThread);
    };
    // MY GRID: your grid as words into the thread (FUNC(myGrid)).
    case QUICK_GRID: {
        private _freeKey = ((["freetext"] call EFUNC(messaging,template)) getOrDefault ["order", []]) param [0, "Text.A"];
        ["freetext", [[_freeKey, [] call FUNC(myGrid)]], [], _id] call EFUNC(messaging,submit);
        GVAR(askSent) = [_id, _word, CBA_missionTime];
    };
    // A phrase of the player's Quick replies: its words into the thread.
    case QUICK_PHRASE: {
        private _freeKey = ((["freetext"] call EFUNC(messaging,template)) getOrDefault ["order", []]) param [0, "Text.A"];
        ["freetext", [[_freeKey, _word]], [], _id] call EFUNC(messaging,submit);
        GVAR(askSent) = [_id, _word, CBA_missionTime];
    };
    default {
        // QUICK_FILE and a crew's question: filed into the thread now.
        [_cardId, _payload, [], _id] call EFUNC(messaging,submit);
        GVAR(askSent) = [_id, _word, CBA_missionTime];
        // ALL IN? (user, 2026-12-24): the crew's goes to every passenger
        // aboard too; the requester's answer settles it for all of them
        // (FUNC(srvAllIn)).
        if (_act isEqualTo ASK_CREW_ACT && _word isEqualTo ALL_IN_WORD) then {[] call FUNC(allInAsk)};
        if ((_ask getOrDefault ["text", ""]) isEqualTo ALL_IN_TEXT && {_cardId in ALL_IN_ANSWERS}) then {
            [call CBA_fnc_currentUnit, _cardId] remoteExecCall [QFUNC(srvAllIn), SERVER_OWNER];
        };
        if (_act isEqualTo QUICK_FILE) then {GVAR(askPick) = []};
    };
};
// A thread's replies come down after one (FUNC(askThread)).
if ((_ask getOrDefault ["kind", ""]) isEqualTo ASK_MODE_THREAD) then {GVAR(asks) deleteAt _id};
[] call FUNC(askChanged);
true
