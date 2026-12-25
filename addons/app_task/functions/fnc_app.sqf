#include "script_component.hpp"
/*
 * Author: YonV
 * TASK: the tasking the aircraft is on, laid out to fly by
 * (docs/new/DESIGN_FLIGHT_APPS.md). It is the air card in its message thread, with the
 * changes sent since.
 *
 *   where it stands, off the thread: TASKED, ACCEPTED, ON TASK, and for a strike
 *   IN, CLEARED HOT, ABORT, BDA SENT
 *   the way to the point steered to, and the time on target counted down
 *   the card's lines
 *   WILCO, then READBACK and IN for a strike, ON TASK for the rest
 *   ABORT until CLEARED HOT, BDA from there
 *   STEER  the next point: IP, target, egress, or pickup and LZ
 *   OPEN   the thread in TAC//MSG;  NEXT  the next open tasking
 *
 * Arguments (app handler):
 * 0: Map display <DISPLAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_display] call tacbft_app_task_fnc_app
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]]];

([_display, "TASK"] call EFUNC(flight,page)) params ["_body", "_vehicle", "_area", "_bottom"];
[TASK_APP] call EFUNC(flight,live);
if (isNull _body) exitWith {};

_area params ["_x0", "_y", "_w"];
private _ink = ["ink"] call EFUNC(tacpad,theme);
private _muted = ["muted"] call EFUNC(tacpad,theme);
private _padY = PAD * HOST_H;
private _rowH = KV_ROW_H;

([_vehicle] call EFUNC(flight,task)) params ["_row", "_at", "_count"];
if (_count isEqualTo 0) exitWith {
    [_body, [_x0, _y, _w, _rowH], "NO TASKING", _muted, KV_TEXT] call EFUNC(tacpad,drawText);
};

private _thread = _row get "threadId";
([_thread] call EFUNC(flight,taskBody)) params ["_card", "_values", "_messages", "_tasking"];
([_row, _messages, _tasking] call FUNC(stage)) params ["_word", "_colour"];
private _points = [_row, _card, _values] call EFUNC(flight,points);
([_vehicle, _thread, _points] call FUNC(steerText)) params ["_name", "_way"];
private _tot = [_values, _tasking] call FUNC(tot);

// --- where it stands, the way there, the time -------------------------------------------
private _root = [_row getOrDefault ["templateId", ""], _card] select (_card isNotEqualTo "");
private _title = toUpper (([_root] call EFUNC(messaging,template)) getOrDefault ["short", ""]);
[_body, [_x0, _y, _w, _rowH], _title, _ink, KV_TEXT, true] call EFUNC(tacpad,drawText);
[_body, [_x0, _y, _w, _rowH], _word, _colour, KV_TEXT, true, "right"] call EFUNC(tacpad,drawText);
_y = _y + _rowH;
private _head = [];
if (_name isNotEqualTo "") then {_head pushBack [_name, _way]};
if (_tot isNotEqualTo "") then {_head pushBack ["TOT", _tot]};
if (_head isNotEqualTo []) then {
    _y = _y + ([_body, [_x0, _y, _w], _head, 1] call EFUNC(tacpad_apps,kvRow)) + _padY;
};

// --- the buttons, from the bottom up ------------------------------------------------------
// What the thread takes now, and whose it is to answer.
private _legal = [_thread] call EFUNC(tacpad,threadLegal);
private _mine = (_row getOrDefault ["claimedBy", ""]) in ["", getPlayerUID player];
private _strike = _card isEqualTo AIR_CARD_CAS;
private _fnc_reply = {
    params ["_label", "_id", ["_text", ""]];
    private _can = _id in _legal && {_mine || _id in [CARD_ABORT, CARD_READBACK]};
    [_label, "line", [{}, {
        params ["_ctrl"];
        (_ctrl getVariable [QEGVAR(tacpad_apps,pageData), []]) call FUNC(reply);
    }] select _can, [_thread, _id, _text]]
};
private _fnc_write = {
    params ["_label", "_id"];
    [_label, "line", [{}, {
        params ["_ctrl"];
        (_ctrl getVariable [QEGVAR(tacpad_apps,pageData), []]) call EFUNC(tacpad,composeOpen);
    }] select (_id in _legal), [_thread, _id]]
};
private _answers = [["WILCO", CARD_WILCO] call _fnc_reply];
if (_strike) then {
    _answers pushBack (["READBACK", CARD_READBACK, [_values] call FUNC(readback)] call _fnc_reply);
    _answers pushBack (["IN", CARD_IN, format ["FROM %1", [round (getDir _vehicle + DEG_FULL / 2) mod DEG_FULL, DIGITS_BEARING] call CBA_fnc_formatNumber]] call _fnc_reply);
    _answers pushBack (if (_word isEqualTo STAGE_HOT) then {["BDA", CARD_BDA] call _fnc_write} else {["ABORT", CARD_ABORT] call _fnc_reply});
} else {
    _answers pushBack (["ON TASK", CARD_ONTASK] call _fnc_reply);
    _answers pushBack (["CANTCO", CARD_CANTCO] call _fnc_write);
};
private _moves = [
    ["STEER", "line", [{}, {
        params ["_ctrl"];
        (_ctrl getVariable [QEGVAR(tacpad_apps,pageData), []]) call FUNC(steer);
        {[TASK_APP] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
    }] select (_points isNotEqualTo []), [_thread, _points]],
    ["OPEN", "line", {
        params ["_ctrl"];
        [_ctrl getVariable [QEGVAR(tacpad_apps,pageData), ""]] call FUNC(openThread);
    }, _thread]
];
if (_count > 1) then {
    private _next = ([_vehicle] call EFUNC(flight,tasks)) select (_at mod _count);
    _moves pushBack [format ["NEXT %1/%2", _at, _count], "line", {
        params ["_ctrl"];
        EGVAR(flight,taskPick) = _ctrl getVariable [QEGVAR(tacpad_apps,pageData), ""];
        {[TASK_APP] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
    }, _next get "threadId"];
};
private _footH = 2 * (([TEXT_LABEL] call EFUNC(tacpad,textH)) + 3 * _padY);
private _footY = _bottom - _footH + _padY;
_footY = [_body, [_x0, _footY, _w], _answers] call EFUNC(flight,buttons);
[_body, [_x0, _footY, _w], _moves] call EFUNC(flight,buttons);

// --- the card -----------------------------------------------------------------------------
if (_card isEqualTo "") exitWith {
    [_body, [_x0, _y, _w, _rowH], "FETCHING...", _muted, KV_TEXT] call EFUNC(tacpad,drawText);
};
[_body, [_x0, _y, _w], [_card, _values] call FUNC(lines), _bottom - _footH] call EFUNC(tacpad,readerKv);
