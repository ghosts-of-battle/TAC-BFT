#include "script_component.hpp"
/*
 * Author: YonV
 * One report from an aircraft, said on the AIR net and kept for the air board.
 * An aircraft's reports go in one thread: the first opens it, the rest answer
 * into it. One the aircraft says by itself (an id) is kept, never sent.
 *
 * Arguments:
 * 0: Aircraft <OBJECT>
 * 1: Report, a REPORT_* id, or "" for one the crew pressed <STRING>
 * 2: What it says, e.g. "JOKER" <STRING>
 * 3: Detail, "" for none <STRING> (optional, default "")
 *
 * Return Value:
 * Sent <BOOL>
 *
 * Example:
 * [_vehicle, "joker", "JOKER", "FUEL 40%"] call tacbft_flight_fnc_report
 *
 * Public: No
 */

params [["_vehicle", objNull, [objNull]], ["_id", "", [""]], ["_word", "", [""]], ["_detail", "", [""]]];
if (isNull _vehicle || _word isEqualTo "") exitWith {false};

_vehicle setVariable [QGVAR(last), [_word, dayTime], true];

// NO AUTOMATIC MESSAGES (user, 2026-12-24: "there should not be any automated
// messages like that"): one the aircraft says by itself is the air board's
// line only; only one the crew pressed is sent.
if (_id isNotEqualTo "") exitWith {false};
if (!EGVAR(messaging,on)) exitWith {false};

private _text = [_word, format ["%1 - %2", _word, _detail]] select (_detail isNotEqualTo "");
private _line = format ["%1 %2", ([_vehicle] call FUNC(name)) # 0, _text];

private _thread = _vehicle getVariable [QGVAR(thread), ""];
if (_thread isNotEqualTo "") then {
    private _rows = EGVAR(messaging,index);
    private _at = _rows findIf {_x isEqualType createHashMap && {(_x getOrDefault ["threadId", ""]) isEqualTo _thread}};
    if (_at < 0 || {((_rows select _at) getOrDefault ["status", ""]) in THREAD_OVER}) then {_thread = ""};
};
private _net = [NET_FALLBACK, NET_AIR] select (NET_AIR in ([] call EFUNC(messaging,netNames)));
GVAR(sent) = [_vehicle, _line];
([TEXT_CARD, [[TEXT_FIELD, _line]], [[], [_net]] select (_thread isEqualTo ""), _thread] call EFUNC(messaging,submit)) params ["_sent"];
if (_sent) then {[NOTE_TITLE, format ["Sent: %1", _text]] call EFUNC(notify,notify)};
_sent
