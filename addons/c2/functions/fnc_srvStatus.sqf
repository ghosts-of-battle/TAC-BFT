#include "script_component.hpp"
/*
 * Author: YonV
 * Sets or clears a board cell by hand (TAC-BFT docs/DESIGN_C2_APP.md,
 * Clicking a cell): a leader (FUNC(canEdit)) on any row, a squad's member on
 * his own. A status set by hand is marked manual and never overwritten by the
 * tick. Set on his own row it is also a report to C2.reports; set by a
 * commander on another squad's row it is a board note only. A client sends it
 * by remoteExecCall to the server; the unit must be the sending machine's
 * own, checked first.
 *
 * Arguments:
 * 0: The sender <OBJECT>
 * 1: Squad name, a board row <STRING>
 * 2: Column key, a board column <STRING>
 * 3: Status, one of STATUSES, or "" to clear <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * [player, "TACBFT 1-1", "M12", "set"] remoteExecCall ["tacbft_c2_fnc_srvStatus", 2]
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]], ["_squad", "", [""]], ["_key", "", [""]], ["_status", "", [""]]];

if (!isServer) exitWith {};
if !([_unit] call EFUNC(common,senderIs)) exitWith {
    WARNING_2("c2 srvStatus: refused - machine %1 tried to set a cell as %2",remoteExecutedOwner,_unit);
};
if (isNull _unit) exitWith {};
private _side = side group _unit;
private _board = [_side] call FUNC(srvBoard);
private _rows = _board get "rows";
private _row = _rows param [_rows findIf {(toUpper _x) isEqualTo toUpper _squad}, ""];
if (_row isEqualTo "" || _key isEqualTo "" || {!(_key in ([_board, _row] call FUNC(squadKeys)))}) exitWith {};
if (_status isNotEqualTo "" && {!(_status in STATUSES)}) exitWith {};
private _member = [_unit, _row] call FUNC(isMember);
if (!_member && {!([_unit] call FUNC(canEdit))}) exitWith {};

if ([_side, _row, _key, _status, getPlayerUID _unit, true] call FUNC(srvSetStatus) && _member && _status isNotEqualTo "") then {
    private _line = [_row, [_status] call FUNC(statusText), [_key] call FUNC(columnName), getPosATL _unit] call FUNC(reportLine);
    [_side, _row, _line, _unit, false] call FUNC(srvReport);
};
[_side] call FUNC(srvBoardPublish);
