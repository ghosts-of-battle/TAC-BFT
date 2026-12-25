#include "script_component.hpp"
/*
 * Author: YonV
 * Sets or clears a squad's override (TAC-BFT docs/DESIGN_C2_APP.md, Override
 * status): one line of free text, cut to OVERRIDE_MAX, drawn across the
 * row's columns until cleared; the statuses under it keep updating. Set by a
 * member of the squad - and posted to C2.reports as one line from it; cleared
 * by a member, HQ (FUNC(isHQ)) or a leader. A client sends it by
 * remoteExecCall to the server; the unit must be the sending machine's own,
 * checked first.
 *
 * Arguments:
 * 0: The sender <OBJECT>
 * 1: Squad name, a board row <STRING>
 * 2: Text, "" to clear <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * [player, "TACBFT 1-1", "IN CONTACT N OF RP 1, 1 WIA, NEED SMOKE"] remoteExecCall ["tacbft_c2_fnc_srvOverride", 2]
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]], ["_squad", "", [""]], ["_text", "", [""]]];

if (!isServer) exitWith {};
if !([_unit] call EFUNC(common,senderIs)) exitWith {
    WARNING_2("c2 srvOverride: refused - machine %1 tried to set an override as %2",remoteExecutedOwner,_unit);
};
if (isNull _unit) exitWith {};
private _side = side group _unit;
private _board = [_side] call FUNC(srvBoard);
private _rows = _board get "rows";
private _row = _rows param [_rows findIf {(toUpper _x) isEqualTo toUpper _squad}, ""];
if (_row isEqualTo "") exitWith {};
private _member = [_unit, _row] call FUNC(isMember);
_text = toUpper trim _text;
if (count _text > OVERRIDE_MAX) then {_text = _text select [0, OVERRIDE_MAX]};
private _overrides = _board get "override";

if (_text isEqualTo "") then {
    if (_member || {[_unit] call FUNC(isHQ)}) then {_overrides deleteAt _row};
} else {
    if (!_member) exitWith {};
    _overrides set [_row, [_text, [] call FUNC(clock), getPlayerUID _unit]];
    private _line = [_row, WORD_OVERRIDE, _text, getPosATL _unit] call FUNC(reportLine);
    [_side, _row, _line, _unit, false] call FUNC(srvReport);
};
[_side] call FUNC(srvBoardPublish);
