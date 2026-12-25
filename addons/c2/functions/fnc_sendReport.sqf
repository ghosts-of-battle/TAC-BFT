#include "script_component.hpp"
/*
 * Author: YonV
 * Files a board report to C2.reports from this player, on the server's word
 * (FUNC(srvReport)): one freetext line through tacbft_messaging_fnc_submit, the
 * way the action-key report always went. Taken only from the server.
 *
 * Arguments:
 * 0: The line <STRING>
 *
 * Return Value:
 * Sent <BOOL>
 *
 * Example:
 * ["TACBFT 1-1 CROSSED PL BLUE 123456 14:05"] remoteExecCall ["tacbft_c2_fnc_sendReport", _unit]
 *
 * Public: No
 */

params [["_line", "", [""]]];

if (!hasInterface || _line isEqualTo "" || {!([] call EFUNC(common,fromServer))}) exitWith {false};
if (isNil QEFUNC(messaging,submit)) exitWith {false};
([REPORT_TEMPLATE, [[REPORT_FIELD, _line]], [REPORT_NET], "", "", [], getPosATL player] call EFUNC(messaging,submit)) params ["_sent"];
if (_sent) then {[NOTE_TITLE, format ["Reported: %1", _line], NOTE_COLOUR] call EFUNC(notify,notify)};
_sent
