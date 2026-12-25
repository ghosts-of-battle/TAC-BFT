#include "script_component.hpp"
/*
 * Author: YonV
 * The channels of a list host's TAC//MSG (FUNC(readerChannels), FUNC(chatKey); user, 2026-12-24:
 * "If you don't have the channels, how can you change the channel? How can
 * you subscribe to channels?"), in the order it is drawn. The same nets and
 * order as the reader's rail (FUNC(readerRail)): what this man may see
 * (tacbft_messaging_fnc_railNets, and any B: box the index holds that he may
 * see), a sub-net under its parent ("FIRES.cas" under FIRES), a support
 * asset's box by its call sign.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Rows [[net, label, sub-net, can be subscribed to, unread]] <ARRAY>
 *
 * Example:
 * [] call tacbft_tacpad_fnc_chatRows
 *
 * Public: No
 */

if (isNil QEFUNC(messaging,railNets)) exitWith {[]};
private _index = missionNamespace getVariable [QEGVAR(messaging,index), []];
private _nets = +([player] call EFUNC(messaging,railNets));
{
    if !(_x isEqualType createHashMap) then {continue};
    private _box = _x getOrDefault ["boxId", ""];
    if (_box isEqualType "" && {(_box select [0, 2]) == "B:"}) then {
        private _boxNet = _box select [2];
        if (isNil QEFUNC(messaging,netSeen) || {[player, _boxNet] call EFUNC(messaging,netSeen)}) then {
            _nets pushBackUnique _boxNet;
        };
    };
} forEach _index;

private _named = if (isNil QEFUNC(messaging,subscribe)) then {[]} else {([] call EFUNC(messaging,netNames)) apply {toUpper _x}};
private _supportNames = !isNil QEFUNC(support,boxName);
private _fnc_unread = {
    params ["_net"];
    private _boxes = [format ["B:%1", _net], format ["G:%1", _net]];
    private _n = 0;
    {
        if (_x isEqualType createHashMap && {(_x getOrDefault ["boxId", ""]) in _boxes}) then {_n = _n + (_x getOrDefault ["unread", 0])};
    } forEach _index;
    _n
};

private _rows = [];
private _fnc_add = {
    params ["_net", "_label", "_sub"];
    _rows pushBack [_net, _label, _sub, (toUpper _net) in _named, [_net] call _fnc_unread];
};
{
    private _net = _x;
    private _dot = _net find READER_SUBNET_SEP;
    private _asset = "";
    if (_supportNames) then {_asset = [_net] call OPTFUNC(support,boxName)};
    if (_asset isNotEqualTo "") then {
        [_net, _asset, false] call _fnc_add;
        continue;
    };
    if (_dot < 0) then {
        [_net, toUpper _net, false] call _fnc_add;
        private _head = _net + READER_SUBNET_SEP;
        {
            if ((_x find _head) isEqualTo 0) then {[_x, toUpper (_x select [count _head]), true] call _fnc_add};
        } forEach _nets;
    } else {
        // Under a parent he does not see, by its own name (MEDEVAC for a man
        // who is not a medic).
        if !((_net select [0, _dot]) in _nets) then {[_net, toUpper (_net select [_dot + 1]), false] call _fnc_add};
    };
} forEach _nets;
_rows
