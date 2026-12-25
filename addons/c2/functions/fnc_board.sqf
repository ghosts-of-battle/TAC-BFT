#include "script_component.hpp"
/*
 * Author: YonV
 * A side's board as this machine last heard it, as hashmaps: built from the
 * published tacbft_c2_board_<SIDE> (FUNC(srvBoardPublish)) and kept until it
 * changes. The answer is shared - read it, do not change it.
 *
 *     columns   BOARD_COLUMNS keys: "", a measure id, or "mk:<marker>"
 *     rows      up to BOARD_ROWS squad names, in ORBAT order
 *     status    "<squad>|<column key>" -> [status, time, uid, manual]
 *     override  squad -> [text, time, uid]
 *     tic       squad -> [on, time, uid]
 *     orders    squad -> [column key, "move"|"hold", ""|"wilco"|"cantco", time,
 *               thread id]
 *     last      [the last report line, time] - the tile's event
 *
 * Times are the game clock, "hh:mm" (FUNC(clock)).
 *
 * Arguments:
 * 0: Side <SIDE> (optional, default the player's)
 *
 * Return Value:
 * Board, an empty hashmap when the side has none <HASHMAP>
 *
 * Example:
 * private _board = [west] call tacbft_c2_fnc_board
 *
 * Public: Yes
 */

params [["_side", side group player, [sideUnknown]]];

private _sideText = [_side] call EFUNC(common,sideToText);
private _raw = missionNamespace getVariable [format ["%1_%2", QGVAR(board), _sideText], []];
(GVAR(boardCache) getOrDefault [_sideText, [0, createHashMap]]) params ["_seen", "_board"];
if (_raw isEqualTo _seen) exitWith {_board};

_board = createHashMapFromArray _raw;
{
    _board set [_x, createHashMapFromArray (_board getOrDefault [_x, []])];
} forEach ["status", "override", "tic", "orders", "tracks"];
GVAR(boardCache) set [_sideText, [_raw, _board]];
_board
