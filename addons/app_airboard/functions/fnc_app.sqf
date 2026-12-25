#include "script_component.hpp"
/*
 * Author: YonV
 * AIR BOARD: one row per aircraft of the side (docs/new/DESIGN_FLIGHT_APPS.md):
 * call sign, type, crew, mission, status, fuel, weapons, time on station, task and
 * the last report. A press picks the aircraft; then
 *
 *   MISSION  what it is out for; NONE clears it. Everyone on the side sees it
 *   MESSAGE  writes to its crew
 *   TASK     sends its crew a card
 *   MAP      moves the map to it
 *   SORT, SHOW  the order, and which aircraft
 *
 * An AI crew reads no messages, so MESSAGE and TASK are dead for one.
 *
 * Arguments (app handler):
 * 0: Map display <DISPLAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_display] call tacbft_app_airboard_fnc_app
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]]];

([_display, "AIR BOARD", PAGE_W, PAGE_H] call EFUNC(tacpad,appFrame)) params ["", "_body"];
[BOARD_APP] call EFUNC(flight,live);
if (isNull _body) exitWith {};

([] call EFUNC(tacpad,theme)) params ["", "_ink", "", "_line"];
private _muted = ["muted"] call EFUNC(tacpad,theme);
(ctrlPosition _body) params ["", "", "_bodyW", "_bodyH"];
private _pad = PAD * HOST_W;
private _padY = PAD * HOST_H;
private _rowH = KV_ROW_H;
private _w = _bodyW - 2 * _pad;

// --- the rows, as SHOW and SORT have them --------------------------------------------
(SORTS select GVAR(sortAt)) params ["_sortWord", "_sortBy"];
private _show = SHOWS select GVAR(showAt);
private _rows = [] call FUNC(rows);
private _all = count _rows;
_rows = _rows select {
    switch (_show) do {
        case SHOW_FLYING: {(_x # ROW_STATUS) isNotEqualTo STATUS_GROUND};
        case SHOW_STATION: {(_x # ROW_STATUS) isEqualTo STATUS_STATION};
        case SHOW_LOW: {(_x # ROW_FUEL) <= (([_x # ROW_VEHICLE] call EFUNC(flight,limits)) # 0)};
        default {true};
    }
};
private _keyed = [];
{_keyed pushBack [_x # _sortBy, _x # ROW_NAME, _forEachIndex]} forEach _rows;
_keyed sort true;
_rows = _keyed apply {_rows select (_x # 2)};

// --- the header -----------------------------------------------------------------------
private _columns = COLUMNS;
private _fnc_cell = {
    params ["_at", "_top", "_text", "_colour", ["_bold", false]];
    private _left = (_columns select _at) # 1;
    private _right = (_columns param [_at + 1, ["", 1]]) # 1;
    [_body, [_pad + _left * _w, _top, (_right - _left) * _w - _pad, _rowH], _text, _colour, KV_TEXT, _bold] call EFUNC(tacpad,drawText);
};
{[_forEachIndex, _padY, _x # 0, _muted] call _fnc_cell} forEach _columns;
private _y = _padY + _rowH;
[_body, [0, _y, _bodyW, RULE_THICK * pixelH], _ink] call EFUNC(tacpad,drawFill);
_y = _y + RULE_THICK * pixelH;

// --- the aircraft ---------------------------------------------------------------------
private _footH = 2 * (([TEXT_LABEL] call EFUNC(tacpad,textH)) + 3 * _padY) + _padY;
private _room = floor ((_bodyH - _footH - _y) / _rowH);
if (_rows isEqualTo []) then {
    [_body, [_pad, _y, _w, _rowH], ["NO AIRCRAFT LIKE THAT", "NO AIRCRAFT"] select (_all isEqualTo 0), _muted, KV_TEXT] call EFUNC(tacpad,drawText);
};
private _over = count _rows - _room;
if (_over > 0) then {_rows resize (_room - 1)};
{
    private _vehicle = _x # ROW_VEHICLE;
    if (_vehicle isEqualTo GVAR(picked)) then {
        [_body, [0, _y, _bodyW, _rowH], [_ink # 0, _ink # 1, _ink # 2, PICK_ALPHA]] call EFUNC(tacpad,drawFill);
    };
    {
        _x params ["_text", ["_colour", _ink], ["_bold", false]];
        [_forEachIndex, _y, _text, _colour, _bold] call _fnc_cell;
    } forEach [
        [_x # ROW_NAME, _ink, true],
        [_x # ROW_TYPE],
        [_x # ROW_CREW],
        [_x # ROW_MISSION],
        [_x # ROW_STATUS],
        [format ["%1%2", round ((_x # ROW_FUEL) * PERCENT), "%"], [_vehicle] call EFUNC(flight,fuelColour)],
        [_x # ROW_ARMS, [_x # ROW_ARMS] call EFUNC(flight,armsColour)],
        [_x # ROW_STATION],
        [_x # ROW_TASK],
        [_x # ROW_LAST]
    ];
    [_body, [0, _y + _rowH - RULE_THIN * pixelH, _bodyW, RULE_THIN * pixelH], _line] call EFUNC(tacpad,drawFill);
    private _hit = [_body, [0, _y, _bodyW, _rowH], {
        params ["_ctrl"];
        private _pressed = _ctrl getVariable [QGVAR(vehicle), objNull];
        GVAR(picked) = [_pressed, objNull] select (_pressed isEqualTo GVAR(picked));
        {[BOARD_APP] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
    }] call EFUNC(tacpad,drawHit);
    _hit setVariable [QGVAR(vehicle), _vehicle];
    _y = _y + _rowH;
} forEach _rows;
if (_over > 0) then {
    [_body, [_pad, _y, _w, _rowH], format ["+%1 MORE", _over + 1], _muted, KV_TEXT] call EFUNC(tacpad,drawText);
};

// --- the picked aircraft's mission, and the buttons --------------------------------------
private _vehicle = GVAR(picked);
private _there = !isNull _vehicle && {alive _vehicle};
private _mission = if (_there) then {_vehicle getVariable [QGVAR(mission), ""]} else {""};
private _setMission = {
    params ["_ctrl"];
    GVAR(picked) setVariable [QGVAR(mission), _ctrl getVariable [QEGVAR(tacpad_apps,pageData), ""], true];
    {[BOARD_APP] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
};
private _buttons = (MISSIONS + [""]) apply {
    [[_x, "NONE"] select (_x isEqualTo ""), ["line", "fill"] select (_there && _x isEqualTo _mission), [{}, _setMission] select _there, _x]
};
private _footY = [_body, [_pad, _bodyH - _footH + _padY, _w], _buttons] call EFUNC(flight,buttons);

private _crewed = _there && {!isNull ([_vehicle] call EFUNC(flight,crewLead))};
private _step = {
    params ["_ctrl"];
    (_ctrl getVariable [QEGVAR(tacpad_apps,pageData), []]) params ["_name", "_count"];
    missionNamespace setVariable [_name, ((missionNamespace getVariable [_name, 0]) + 1) mod _count];
    {[BOARD_APP] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
};
[_body, [_pad, _footY, _w], [
    ["MESSAGE", "line", [{}, {[false] call FUNC(compose)}] select _crewed],
    ["TASK", "line", [{}, {[true] call FUNC(compose)}] select _crewed],
    ["MAP", "line", [{}, {[getPosASL GVAR(picked)] call EFUNC(flight,mapTo)}] select _there],
    [format ["SORT: %1", _sortWord], "line", _step, [QGVAR(sortAt), count SORTS]],
    [format ["SHOW: %1", _show], "line", _step, [QGVAR(showAt), count SHOWS]]
]] call EFUNC(flight,buttons);
