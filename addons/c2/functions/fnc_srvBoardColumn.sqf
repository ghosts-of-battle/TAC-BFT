#include "script_component.hpp"
/*
 * Author: YonV
 * Sets one board column (TAC-BFT docs/DESIGN_C2_APP.md, Clicking a column
 * title): a measure of the sender's side whose type can be a column, a map
 * marker ("mk:<name>", tracked as a point), or "" (CLEAR). A key already in
 * another column moves, with the squads' own picks in it (FUNC(srvBoardTrack));
 * a column given another key loses them. Leaders only (FUNC(canEdit)); the board is the
 * side's. A client sends it by remoteExecCall to the server; the unit must be
 * the sending machine's own, checked first.
 *
 * Arguments:
 * 0: The sender <OBJECT>
 * 1: Column, 0 to BOARD_COLUMNS - 1 <NUMBER>
 * 2: Column key <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * [player, 2, "M12"] remoteExecCall ["tacbft_c2_fnc_srvBoardColumn", 2]
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]], ["_slot", -1, [0]], ["_key", "", [""]]];

if (!isServer) exitWith {};
if !([_unit] call EFUNC(common,senderIs)) exitWith {
    WARNING_2("c2 srvBoardColumn: refused - machine %1 tried to set a column as %2",remoteExecutedOwner,_unit);
};
if (isNull _unit || {!([_unit] call FUNC(canEdit))}) exitWith {};
_slot = round _slot;
if (_slot < 0 || _slot >= BOARD_COLUMNS) exitWith {};

private _side = side group _unit;
if !([_side, _key] call FUNC(boardKeyValid)) exitWith {
    [NOTE_TITLE, "That cannot be a board column.", NOTE_WARN] remoteExecCall [QEFUNC(notify,notify), _unit];
};

private _board = [_side] call FUNC(srvBoard);
private _columns = _board get "columns";
private _tracks = _board get "tracks";
// A column that moves or changes takes the squads' own picks in it along: the
// moved one's go with it, a changed one's go (user, 2026-12-20).
private _fnc_tracksOf = {
    params ["_at"];
    private _suffix = format [CELL_KEY, "", _at];
    (keys _tracks) select {(_x select [count _x - count _suffix]) isEqualTo _suffix}
};
private _from = [_columns find _key, -1] select (_key isEqualTo "");
if ((_columns # _slot) isNotEqualTo _key) then {
    {_tracks deleteAt _x} forEach ([_slot] call _fnc_tracksOf);
};
if (_from >= 0 && _from isNotEqualTo _slot) then {
    private _suffix = count format [CELL_KEY, "", _from];
    {
        _tracks set [format [CELL_KEY, _x select [0, count _x - _suffix], _slot], _tracks deleteAt _x];
    } forEach ([_from] call _fnc_tracksOf);
    _columns set [_from, ""];
};
_columns set [_slot, _key];
[_side] call FUNC(srvBoardPublish);
