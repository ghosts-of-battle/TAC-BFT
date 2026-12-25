#include "script_component.hpp"
/*
 * Author: YonV
 * The report prompt, in tacbft_c2_reportMode PROMPT, on the server's word
 * (FUNC(srvReport)): the line is this player's reportable event for
 * REPORT_WINDOW seconds, sent with the action key (FUNC(report)). Taken only
 * from the server.
 *
 * Arguments:
 * 0: The line <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_line] remoteExecCall ["tacbft_c2_fnc_promptReport", _leader]
 *
 * Public: No
 */

params [["_line", "", [""]]];

if (!hasInterface || _line isEqualTo "" || {!([] call EFUNC(common,fromServer))}) exitWith {};
GVAR(event) = [_line, CBA_missionTime];
// The action key as bound - F9, or numpad 9 in the numpad layout.
private _key = if (isNil QEFUNC(devices,keyLabel)) then {"F9"} else {[QEGVAR(watch,action)] call EFUNC(devices,keyLabel)};
[NOTE_TITLE, format ["%1  -  %2: REPORT", _line, _key], NOTE_COLOUR] call EFUNC(notify,notify);
