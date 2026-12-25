#include "script_component.hpp"
/*
 * Author: YonV
 * The action key near a measure, in tacbft_c2_reportMode PROMPT: within
 * REPORT_WINDOW seconds of the server's prompt (FUNC(promptReport)), the
 * action key (F9; numpad 9 in the numpad layout) sends the prompted line -
 * "<squad> <STATUS> <name> <grid> <hh:mm>" - to REPORT_NET.
 * Called by tacbft_watch when the action key has no target to act on.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Sent <BOOL>
 *
 * Example:
 * [] call tacbft_c2_fnc_report
 *
 * Public: No
 */

GVAR(event) params [["_text", ""], ["_at", -1]];
if (_text isEqualTo "" || {(CBA_missionTime - _at) > REPORT_WINDOW} || {isNil QEFUNC(messaging,submit)}) exitWith {false};

([REPORT_TEMPLATE, [[REPORT_FIELD, _text]], [REPORT_NET], "", "", [], getPosATL player] call EFUNC(messaging,submit)) params ["_sent", "_why"];
[NOTE_TITLE, [format ["Not sent: %1", _why], format ["Reported: %1", _text]] select _sent, [NOTE_WARN, NOTE_COLOUR] select _sent] call EFUNC(notify,notify);
if (_sent) then {GVAR(event) = []};
_sent
