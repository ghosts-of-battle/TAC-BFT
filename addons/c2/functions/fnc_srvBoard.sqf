#include "script_component.hpp"
/*
 * Author: YonV
 * A side's board (GVAR(boards), keyed by the side's text, "WEST"), made when
 * the side has none (TAC-BFT
 * docs/DESIGN_C2_APP.md, Board): BOARD_COLUMNS empty columns, the rows from
 * FUNC(boardRows), no statuses, overrides, TICs or orders yet. Server only;
 * FUNC(srvBoardPublish) sends it.
 *
 * Arguments:
 * 0: Side <SIDE>
 *
 * Return Value:
 * Board <HASHMAP>
 *
 * Example:
 * private _board = [west] call tacbft_c2_fnc_srvBoard
 *
 * Public: No
 */

params [["_side", sideUnknown, [sideUnknown]]];

private _sideText = [_side] call EFUNC(common,sideToText);
private _board = GVAR(boards) getOrDefault [_sideText, createHashMap];
if (_board isNotEqualTo createHashMap) exitWith {_board};

private _columns = [];
_columns resize [BOARD_COLUMNS, ""];
_board = createHashMapFromArray [
    ["columns", _columns],
    ["rows", [_side] call FUNC(boardRows)],
    ["status", createHashMap],
    ["tracks", createHashMap],
    ["override", createHashMap],
    ["tic", createHashMap],
    ["orders", createHashMap],
    ["last", ["", ""]]
];
GVAR(boards) set [_sideText, _board];
_board
