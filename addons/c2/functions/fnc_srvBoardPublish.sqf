#include "script_component.hpp"
/*
 * Author: YonV
 * Sends a side's board as tacbft_c2_board_<SIDE> - [key, value] pairs, the
 * status, override, tic and orders maps as pairs too (FUNC(board) rebuilds
 * them) - only when it changed since it was last sent. Statuses of columns
 * no longer on the board are dropped first. JIP clients get it from the
 * public variable. Server only.
 *
 * Arguments:
 * 0: Side <SIDE>
 *
 * Return Value:
 * Sent <BOOL>
 *
 * Example:
 * [west] call tacbft_c2_fnc_srvBoardPublish
 *
 * Public: No
 */

params [["_side", sideUnknown, [sideUnknown]]];

if (!isServer) exitWith {false};
private _sideText = [_side] call EFUNC(common,sideToText);
private _board = GVAR(boards) getOrDefault [_sideText, createHashMap];
if (_board isEqualTo createHashMap) exitWith {false};

// A cell is "<squad>|<column key>"; the key may itself hold a bar (a marker).
// A squad's own pick for a column (FUNC(srvBoardTrack)) keeps its cells too.
private _columns = _board get "columns";
private _status = _board get "status";
private _tracks = _board get "tracks";
private _kept = _columns + values _tracks;
{
    private _column = _x select [(_x find "|") + 1];
    if !(_column in _kept) then {_status deleteAt _x};
} forEach (keys _status);

private _pairs = [
    ["columns", _columns],
    ["rows", _board get "rows"],
    ["status", _status toArray false],
    ["tracks", _tracks toArray false],
    ["override", (_board get "override") toArray false],
    ["tic", (_board get "tic") toArray false],
    ["orders", (_board get "orders") toArray false],
    ["last", _board get "last"]
];
if (_pairs isEqualTo (GVAR(boardSent) getOrDefault [_sideText, []])) exitWith {false};
GVAR(boardSent) set [_sideText, +_pairs];
private _var = format ["%1_%2", QGVAR(board), _sideText];
// A copy: the columns and rows in it are the live board's own arrays, and on the
// host a change to them would change what the app last drew as well, so it never
// saw one (user, 2026-12-13: "this was slow to update").
missionNamespace setVariable [_var, +_pairs];
publicVariable _var;
true
