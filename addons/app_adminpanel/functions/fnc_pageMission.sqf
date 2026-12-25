#include "script_component.hpp"
/*
 * Author: YonV
 * MISSION: its name, the endings it has, END MISSION (two presses), the
 * shot log to the server's RPT, on or off, and the markers' COPY, SAVE and
 * LOAD (FUNC(markers)).
 *
 * Arguments:
 * 0: The page's body <CONTROL>
 * 1: Width <NUMBER>
 * 2: Row height <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_body, _w, _rowH] call tacbft_app_adminpanel_fnc_pageMission
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_w", 0, [0]], ["_rowH", 0, [0]]];

private _top = [_body, 0, _w, _rowH, "MISSION", toUpper briefingName] call FUNC(row);
_top = _top + PAD * HOST_H;

// The mission's own endings, or the engine's two when it has none.
private _endings = ("true" configClasses (missionConfigFile >> "CfgDebriefing")) apply {configName _x};
if (_endings isEqualTo []) then {_endings = ["end1", "loser"]};
if !(GVAR(ending) in _endings) then {GVAR(ending) = _endings # 0};

_top = [_body, _top, _w, _rowH, "ENDING"] call FUNC(heading);
{
    private _title = getText (missionConfigFile >> "CfgDebriefing" >> _x >> "title");
    private _word = toUpper ([_title, _x] select (_title isEqualTo ""));
    _top = [_body, _top, _w, _rowH, [[_word, {params ["_id"]; GVAR(ending) = _id; [] call FUNC(redraw)}, [_x], _x isEqualTo GVAR(ending)]]] call FUNC(buttons);
} forEach _endings;

private _armed = ["end", true] call FUNC(armed);
_top = [_body, _top + PAD * HOST_H, _w, _rowH, [
    [["END MISSION", "PRESS AGAIN TO END"] select _armed, {
        if !(["end"] call FUNC(armed)) exitWith {};
        ["end", objNull, [GVAR(ending)]] call FUNC(act);
    }, [], false, [[], RGBA_BAD] select _armed]
]] call FUNC(buttons);

private _shots = GVAR(stats) param [5, false];
_top = [_body, _top + PAD * HOST_H, _w, _rowH, "LOG SHOTS TO THE SERVER RPT"] call FUNC(heading);
_top = [_body, _top, _w, _rowH, [
    [["OFF", "ON"] select _shots, {["shots"] call FUNC(act)}, [], _shots]
]] call FUNC(buttons);

// Every map marker: to the clipboard as script, or kept in this admin's
// profile for this map and put back later (user, 2026-12-24).
_top = [_body, _top + PAD * HOST_H, _w, _rowH, "MARKERS"] call FUNC(heading);
[_body, _top, _w, _rowH, [
    ["COPY", {["copy"] call FUNC(markers)}],
    ["SAVE", {["save"] call FUNC(markers)}],
    ["LOAD", {["load"] call FUNC(markers)}]
]] call FUNC(buttons);
