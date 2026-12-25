#include "script_component.hpp"
/*
 * Author: YonV
 * A channel's name and note, the same in the LAYERS pane, DRAW ON LAYER and
 * DROP MARK (user, 2026-12-20: layout B, "named from the mission's own
 * names"): MY MAP is ME, only you; a channel read by its squad is named after
 * the player's group, one read by its platoon after his platoon; the rest keep
 * their name and say who is on them (their who[]).
 *
 * Arguments:
 * 0: Channel id, or its layer id "ch:<id>" <STRING>
 *
 * Return Value:
 * [name, note] <ARRAY>
 *
 * Example:
 * ["squad"] call tacbft_draw_fnc_channelName
 *
 * Public: No
 */

params [["_id", "", [""]]];

private _prefix = format [CHANNEL_LAYER, ""];
if ((_id find _prefix) isEqualTo 0) then {_id = _id select [count _prefix]};
if (_id isEqualTo CHANNEL_MINE) exitWith {[CHANNEL_MINE_NAME, CHANNEL_NOTE_MINE]};
private _row = [_id] call FUNC(channel);
if (_row isEqualTo []) exitWith {[toUpper _id, ""]};
_row params ["", "_name", "_read"];
private _reads = _read apply {toLowerANSI _x};
private _own = groupId group (call CBA_fnc_currentUnit);

if ("own_squad" in _reads && _own isNotEqualTo "") exitWith {[toUpper _own, CHANNEL_NOTE_SQUAD]};
if ("own_platoon" in _reads && {!isNil QEFUNC(players,platoonOf)}) then {
    private _platoon = [_own] call OPTFUNC(players,platoonOf);
    if (_platoon isNotEqualTo "") then {_name = toUpper _platoon};
};
if ("own_platoon" in _reads) exitWith {[_name, CHANNEL_NOTE_PLATOON]};

private _words = [];
{
    (_x splitString ":") params [["_head", ""], ["_arg", ""]];
    private _word = (CHANNEL_RULE_WORDS) getOrDefault [toLowerANSI _x, ""];
    if (_word isEqualTo "") then {
        _word = toUpper _arg;
        if (toLowerANSI _head isEqualTo "var" && {(toLowerANSI (_arg select [0, 2])) isEqualTo "is"}) then {_word = toUpper (_arg select [2])};
    };
    if (_word isNotEqualTo "") then {_words pushBackUnique _word};
} forEach _read;
[_name, ["", format [CHANNEL_NOTE_DRAWN, _words joinString ", "]] select (_words isNotEqualTo [])]
