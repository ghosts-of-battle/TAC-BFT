#include "script_component.hpp"
/*
 * Author: YonV
 * Sets one squad's own measure or map marker for a board column (user,
 * 2026-12-20: "each unit will need a different marker for each control"):
 * the cell then tracks that key, and shows its name over its status. "" goes
 * back to the column's key. A member of the squad or a leader (FUNC(canEdit));
 * the board is the side's. A client sends it by remoteExecCall to the server;
 * the unit must be the sending machine's own, checked first.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Column, 0 to BOARD_COLUMNS - 1 <NUMBER>
 * 2: Squad name <STRING>
 * 3: Key: a measure id, "mk:<marker>", or "" <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * [player, 0, "Alpha 1-2", "mk:obj2"] remoteExecCall ["tacbft_c2_fnc_srvBoardTrack", 2]
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]], ["_slot", -1, [0]], ["_squad", "", [""]], ["_key", "", [""]]];

if (!isServer) exitWith {};
if !([_unit] call EFUNC(common,senderIs)) exitWith {
    WARNING_2("c2 srvBoardTrack: refused - machine %1 tried to set a squad's column as %2",remoteExecutedOwner,_unit);
};
if (isNull _unit) exitWith {};
_slot = round _slot;
if (_slot < 0 || _slot >= BOARD_COLUMNS) exitWith {};

private _side = side group _unit;
private _board = [_side] call FUNC(srvBoard);
private _rows = _board get "rows";
private _row = _rows param [_rows findIf {(toUpper _x) isEqualTo toUpper _squad}, ""];
if (_row isEqualTo "" || {((_board get "columns") # _slot) isEqualTo ""}) exitWith {};
if (!([_unit, _row] call FUNC(isMember)) && {!([_unit] call FUNC(canEdit))}) exitWith {};
if !([_side, _key] call FUNC(boardKeyValid)) exitWith {
    [NOTE_TITLE, "That cannot be tracked on the board.", NOTE_WARN] remoteExecCall [QEFUNC(notify,notify), _unit];
};

private _tracks = _board get "tracks";
private _cell = format [CELL_KEY, _row, _slot];
if (_key isEqualTo "" || {_key isEqualTo ((_board get "columns") # _slot)}) then {
    _tracks deleteAt _cell;
} else {
    _tracks set [_cell, _key];
};
[_side] call FUNC(srvBoardPublish);
