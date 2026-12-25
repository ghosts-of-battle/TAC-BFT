#include "script_component.hpp"
/*
 * Author: YonV
 * THREAT: what can hurt the aircraft (docs/new/DESIGN_FLIGHT_APPS.md): missile launches at
 * it, then reported enemy air defense and aircraft, the nearest first, each with its
 * bearing and distance. Red is a launch, or inside a threat's ring; the rings are on
 * the map.
 *
 *   RANGE  how far out it looks;  SHOW  all, air defense, aircraft, launches
 *   MAP    moves the map to the picked one
 *   MARK   the picked launch's bearing as a line on your own map
 *   SHARE  says the picked one, or the newest launch, on the AIR net
 *
 * Arguments (app handler):
 * 0: Map display <DISPLAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_display] call tacbft_app_threat_fnc_app
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]]];

([_display, "THREAT"] call EFUNC(flight,page)) params ["_body", "_vehicle", "_area", "_bottom"];
[THREAT_APP] call EFUNC(flight,live);
if (isNull _body) exitWith {};

_area params ["_x0", "_y", "_w"];
([] call EFUNC(tacpad,theme)) params ["", "_ink", "", "_line"];
private _muted = ["muted"] call EFUNC(tacpad,theme);
private _padY = PAD * HOST_H;
private _rowH = KV_ROW_H;
private _rows = [_vehicle] call FUNC(contacts);

// --- the list --------------------------------------------------------------------------
private _footH = 2 * (([TEXT_LABEL] call EFUNC(tacpad,textH)) + 3 * _padY);
private _room = (floor ((_bottom - _footH - _y) / _rowH)) max 1;
if (_rows isEqualTo []) then {
    [_body, [_x0, _y, _w, _rowH], "NOTHING REPORTED", _muted, KV_TEXT] call EFUNC(tacpad,drawText);
};
{
    private _id = _x # ROW_ID;
    private _top = _y + _forEachIndex * _rowH;
    private _launch = (_x # ROW_KIND) isEqualTo KIND_LAUNCH;
    private _colour = [_ink, FLIGHT_RED] select (_launch || {(_x # ROW_DISTANCE) < (_x # ROW_RING)});
    private _label = [_x # ROW_LABEL, format ["%1 %2", KIND_LAUNCH, _x # ROW_LABEL]] select _launch;
    private _far = if (_launch) then {_x # ROW_WHEN} else {[SAY_DIST, _x # ROW_DISTANCE] call EFUNC(flight,say)};
    if (_id isEqualTo GVAR(picked)) then {
        [_body, [_x0, _top, _w, _rowH], [_ink # 0, _ink # 1, _ink # 2, PICK_ALPHA]] call EFUNC(tacpad,drawFill);
    };
    [_body, [_x0, _top, _w * COL_BEARING, _rowH], _label, _colour, KV_TEXT, true] call EFUNC(tacpad,drawText);
    [_body, [_x0 + _w * COL_BEARING, _top, _w * (COL_DISTANCE - COL_BEARING), _rowH], [_x # ROW_BEARING] call FUNC(bearing), _colour, KV_TEXT] call EFUNC(tacpad,drawText);
    [_body, [_x0 + _w * COL_DISTANCE, _top, _w * (1 - COL_DISTANCE), _rowH], _far, _colour, KV_TEXT, false, "right"] call EFUNC(tacpad,drawText);
    [_body, [_x0, _top + _rowH - RULE_THIN * pixelH, _w, RULE_THIN * pixelH], _line] call EFUNC(tacpad,drawFill);
    private _hit = [_body, [_x0, _top, _w, _rowH], {
        params ["_ctrl"];
        private _pressed = _ctrl getVariable [QGVAR(id), ""];
        GVAR(picked) = [_pressed, ""] select (_pressed isEqualTo GVAR(picked));
        {[THREAT_APP] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
    }] call EFUNC(tacpad,drawHit);
    _hit setVariable [QGVAR(id), _id];
} forEach (_rows select [0, _room]);

// --- the buttons ---------------------------------------------------------------------------
// With nothing picked, MARK and SHARE take the newest launch: it is on top.
private _at = _rows findIf {(_x # ROW_ID) isEqualTo GVAR(picked)};
private _picked = if (_at >= 0) then {_rows select _at} else {[]};
private _first = _rows param [0, []];
if (_picked isEqualTo [] && {_first isNotEqualTo []} && {(_first # ROW_KIND) isEqualTo KIND_LAUNCH}) then {_picked = _first};
private _there = _picked isNotEqualTo [];
private _launch = _there && {(_picked # ROW_KIND) isEqualTo KIND_LAUNCH};

private _step = {
    params ["_ctrl"];
    (_ctrl getVariable [QEGVAR(tacpad_apps,pageData), []]) params ["_name", "_count"];
    missionNamespace setVariable [_name, ((missionNamespace getVariable [_name, 0]) + 1) mod _count];
    {[THREAT_APP] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
};
private _footY = [_body, [_x0, _bottom - _footH + _padY, _w], [
    [format ["RANGE: %1", ([] call FUNC(range)) # 1], "line", _step, [QGVAR(rangeAt), count RANGES_NM]],
    [format ["SHOW: %1", SHOWS select GVAR(showAt)], "line", _step, [QGVAR(showAt), count SHOWS]]
]] call EFUNC(flight,buttons);
[_body, [_x0, _footY, _w], [
    ["MAP", "line", [{}, {
        params ["_ctrl"];
        [_ctrl getVariable [QEGVAR(tacpad_apps,pageData), []]] call EFUNC(flight,mapTo);
    }] select _there, _picked param [ROW_POS, []]],
    ["MARK", "line", [{}, {
        params ["_ctrl"];
        [_ctrl getVariable [QEGVAR(tacpad_apps,pageData), []]] call FUNC(mark);
    }] select _launch, _picked],
    ["SHARE", "line", [{}, {
        params ["_ctrl"];
        [[] call EFUNC(flight,aircraft), _ctrl getVariable [QEGVAR(tacpad_apps,pageData), []]] call FUNC(share);
    }] select _there, _picked]
]] call EFUNC(flight,buttons);
