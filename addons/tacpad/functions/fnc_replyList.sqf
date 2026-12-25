#include "script_component.hpp"
/*
 * Author: YonV
 * A card's quick replies for one side (CfgTacbftReplies.hpp): the mission's
 * tac\bft\replies.hpp list where it has one, else the mod's. Each entry a
 * card - its id, or {"WORD", "cardid"} for that card under its word - or
 * words to send as words.
 *
 * Arguments:
 * 0: The thread's first card id <STRING>
 * 1: The player sent it <BOOL>
 *
 * Return Value:
 * [a list is set, [[word or "" for the card's own, card id or "" for words], ...]] <ARRAY>
 *
 * Example:
 * ["casevac", false] call tacbft_tacpad_fnc_replyList
 *
 * Public: No
 */

params [["_card", "", [""]], ["_sender", false, [false]]];

private _role = [REPLY_RECEIVER, REPLY_SENDER] select _sender;
private _entries = [];
private _set = false;
{
    private _path = _x >> REPLY_CONFIG >> _card >> _role;
    if (isArray _path) exitWith {
        _entries = getArray _path;
        _set = true;
    };
} forEach [missionConfigFile, configFile];
if (!_set) exitWith {[false, []]};

private _known = missionNamespace getVariable [QEGVAR(messaging,templateIds), []];
private _list = [];
{
    if (_x isEqualType "") then {
        private _entry = trim _x;
        if (_entry isEqualTo "") then {continue};
        private _id = toLower _entry;
        _list pushBack ([[toUpper _entry, ""], ["", _id]] select (_id in _known));
        continue;
    };
    if (_x isEqualTypeArray ["", ""]) then {
        _list pushBack [toUpper trim (_x # 0), toLower trim (_x # 1)];
    };
} forEach _entries;

[true, _list]
