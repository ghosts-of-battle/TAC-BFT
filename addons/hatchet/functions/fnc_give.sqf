#include "script_component.hpp"
/*
 * Author: YonV
 * Puts a message in this cockpit's JVMF inbox: its text, over as many messages as
 * it needs, then each of its points as a position the pilot can make a waypoint of.
 *
 * Handed to Hatchet on this machine only, not sent over its net: a message sent
 * there reaches every H-60 crew in the mission.
 *
 * The inbox page has room for JVMF_INBOX messages. When it is full the oldest of
 * the bridge's own goes; it is still in TAC//MSG. Hatchet's are left alone.
 *
 * Arguments:
 * 0: The aircraft <OBJECT>
 * 1: The message's id, given once <STRING>
 * 2: Its thread, for the pilot's answer, "" for none <STRING>
 * 3: Who sent it <STRING>
 * 4: Its lines <ARRAY of STRINGs>
 * 5: Its points [[name, position], ...] <ARRAY> (optional, default [])
 *
 * Return Value:
 * Given now <BOOL>
 *
 * Example:
 * [_vehicle, "M12", "T4", "ALPHA 1-1", ["HOLD AT THE LZ"]] call tacbft_hatchet_fnc_give
 *
 * Public: No
 */

params [["_vehicle", objNull, [objNull]], ["_id", "", [""]], ["_thread", "", [""]], ["_from", "", [""]], ["_lines", [], [[]]], ["_points", [], [[]]]];
if (isNull _vehicle || _id isEqualTo "" || {_id in GVAR(given)}) exitWith {false};
GVAR(given) set [_id, true];

private _texts = [];
for "_i" from 0 to (count _lines - 1) step JVMF_LINES do {
    _texts pushBack [JVMF_TEXT, _lines select [_i, JVMF_LINES], []];
};
{
    _x params ["_name", "_pos"];
    private _height = getTerrainHeightASL _pos;
    // The third line is what Hatchet names the waypoint.
    _texts pushBack [
        JVMF_POSITION,
        [[_pos] call EFUNC(devices,overlayGrid), format ["%1 MSL", round _height], (toUpper _name) select [0, JVMF_WIDTH], _lines param [0, ""]],
        [[_pos # 0, _pos # 1, _height]]
    ];
} forEach _points;

private _to = ([_vehicle] call EFUNC(flight,name)) # 0;
private _sender = [toUpper _from, "TAC//MSG"] select (_from isEqualTo "");
private _time = [dayTime, "HH:MM"] call BIS_fnc_timeToString;
{
    _x params ["_type", "_text", "_data"];
    while {count _text < JVMF_LINES} do {_text pushBack ""};

    private _inbox = missionNamespace getVariable [GVAR(inbox), []];
    while {count _inbox >= JVMF_INBOX} do {
        private _oldest = _inbox findIf {((_x param [0, ""]) find ID_PREFIX) isEqualTo 0};
        if (_oldest < 0) then {break};
        _inbox deleteAt _oldest;
        private _selected = missionNamespace getVariable [GVAR(selected), 0];
        if (_selected > _oldest) then {missionNamespace setVariable [GVAR(selected), _selected - 1]};
    };

    private _own = format ["%1%2/%3", ID_PREFIX, _id, _forEachIndex];
    if (_thread isNotEqualTo "") then {GVAR(threads) set [_own, _thread]};
    [FN_RECEIVE, [_own, _sender, _to, _type, _text, _data, [[_time, _sender, JVMF_SENT, objNull]]]] call FUNC(run);
} forEach _texts;
true
