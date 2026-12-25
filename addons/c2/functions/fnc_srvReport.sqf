#include "script_component.hpp"
/*
 * Author: YonV
 * A board event for C2.reports (TAC-BFT docs/DESIGN_C2_APP.md, Reports). The
 * line becomes the board's last event (the tile) at once. An automatic one
 * goes as tacbft_c2_reportMode says - AUTO sends it, PROMPT asks the squad's
 * man to send it with the action key, OFF only marks the board; one a man set
 * by hand (his own row, his override) is always sent.
 *
 * SENT FROM THE SQUAD'S OWN MAN. tacbft_messaging_fnc_submit files as the
 * machine's player and cannot run on a dedicated server, so the server hands
 * the line to the reporter's machine (FUNC(sendReport)) - or, when the
 * reporter is AI, to the first player alive in his group. With no player the
 * board still moves and the RPT says so. Server only; the caller publishes.
 *
 * Arguments:
 * 0: Side <SIDE>
 * 1: Squad name <STRING>
 * 2: The line (FUNC(reportLine)) <STRING>
 * 3: Who it is from <OBJECT>
 * 4: Automatic - by the board's trigger, not by a man's hand <BOOL>
 *
 * Return Value:
 * None
 *
 * Example:
 * [west, "TACBFT 1-1", _line, _leader, true] call tacbft_c2_fnc_srvReport
 *
 * Public: No
 */

params [
    ["_side", sideUnknown, [sideUnknown]],
    ["_squad", "", [""]],
    ["_line", "", [""]],
    ["_from", objNull, [objNull]],
    ["_auto", true, [false]]
];

([_side] call FUNC(srvBoard)) set ["last", [_line, [] call FUNC(clock)]];
if (_auto && GVAR(reportMode) isEqualTo REPORT_MODE_OFF) exitWith {};

private _who = _from;
if !(isPlayer _who && {alive _who}) then {
    private _group = [_side, _squad] call FUNC(squadGroup);
    _who = (units _group) param [(units _group) findIf {isPlayer _x && {alive _x}}, objNull];
};
if (isNull _who) exitWith {
    INFO_1("c2: no player in %1 to file the report",_squad);
};
if (_auto && GVAR(reportMode) isEqualTo REPORT_MODE_PROMPT) exitWith {
    [_line] remoteExecCall [QFUNC(promptReport), _who];
};
[_line] remoteExecCall [QFUNC(sendReport), _who];
