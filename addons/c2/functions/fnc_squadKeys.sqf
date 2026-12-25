#include "script_component.hpp"
/*
 * Author: YonV
 * What one squad tracks in each board column (user, 2026-12-20: "each unit
 * will need a different marker for each control"): its own measure or map
 * marker for that column when one is picked (the board's "tracks",
 * FUNC(srvBoardTrack)), else the column's.
 *
 * Arguments:
 * 0: Board, the server's or FUNC(board)'s <HASHMAP>
 * 1: Squad name <STRING>
 *
 * Return Value:
 * A key per column, "" for an empty one <ARRAY>
 *
 * Example:
 * [_board, "Alpha 1-1"] call tacbft_c2_fnc_squadKeys
 *
 * Public: No
 */

params [["_board", createHashMap, [createHashMap]], ["_squad", "", [""]]];

private _columns = _board getOrDefault ["columns", []];
private _tracks = _board getOrDefault ["tracks", createHashMap];
if (_tracks isEqualType []) then {_tracks = createHashMapFromArray _tracks};
private _keys = [];
{
    private _own = _tracks getOrDefault [format [CELL_KEY, _squad, _forEachIndex], ""];
    _keys pushBack ([_own, _x] select (_own isEqualTo "" || _x isEqualTo ""));
} forEach _columns;
_keys
