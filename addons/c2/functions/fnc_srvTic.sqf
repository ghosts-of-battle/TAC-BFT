#include "script_component.hpp"
/*
 * Author: YonV
 * Turns a squad's TIC chip on or off (TAC-BFT docs/DESIGN_C2_APP.md, TIC
 * symbol). On: a member of the squad - or, from the server, a TIC message
 * one of them filed (FUNC(srvFiled)). Off: a member, HQ (FUNC(isHQ)) or a
 * leader. It stays as set until changed. A client sends it by remoteExecCall
 * to the server; the unit must be the sending machine's own, checked first.
 *
 * Arguments:
 * 0: The sender <OBJECT>
 * 1: Squad name, a board row <STRING>
 * 2: On <BOOL>
 *
 * Return Value:
 * None
 *
 * Example:
 * [player, "TACBFT 1-1", true] remoteExecCall ["tacbft_c2_fnc_srvTic", 2]
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]], ["_squad", "", [""]], ["_on", false, [false]]];

if (!isServer) exitWith {};
if !([_unit] call EFUNC(common,senderIs)) exitWith {
    WARNING_2("c2 srvTic: refused - machine %1 tried to set a TIC as %2",remoteExecutedOwner,_unit);
};
if (isNull _unit) exitWith {};
private _side = side group _unit;
private _board = [_side] call FUNC(srvBoard);
private _rows = _board get "rows";
private _row = _rows param [_rows findIf {(toUpper _x) isEqualTo toUpper _squad}, ""];
if (_row isEqualTo "") exitWith {};
private _member = [_unit, _row] call FUNC(isMember);
if (_on && {!_member}) exitWith {};
if (!_on && {!_member} && {!([_unit] call FUNC(isHQ))}) exitWith {};

(_board get "tic") set [_row, [_on, [] call FUNC(clock), getPlayerUID _unit]];
[_side] call FUNC(srvBoardPublish);
