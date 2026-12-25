#include "script_component.hpp"
/*
 * Author: YonV
 * AIRSPACE: the airspace measures near the aircraft against its height
 * (docs/new/DESIGN_FLIGHT_APPS.md), nearest first: name, band, and how far or INSIDE.
 * A conflict is red, first, and says the way out: climb above, descend below, or
 * leave by the nearest side.
 *
 *   FILTER   all, the ones that keep aircraft out, conflicts
 *   NEXT     the next row;  a press on a row picks it
 *   MAP      moves the map to the picked one
 *   REQUEST  writes to C2 to enter it
 *
 * ITS DATA IS THE AIR CONTROLS DRAWN ON THE MAP: a DRAW shape given an air
 * CONTROL (ROZ, NO FLY AREA, AIR CORRIDOR, KILL BOX, IMPACT AREA ...) is a C2
 * measure (tacbft_draw_fnc_srvC2), and those of the player's side that are his
 * squad's or shared are the list (FUNC(rows)). With none drawn - a test
 * mission with one aircraft - the list is empty and FILTER, NEXT, MAP and
 * REQUEST have nothing to work on, so they are dead and the page says how to
 * draw one (user, 2026-12-24: "it opens to a window, it doesn't do anything").
 * A line at the top says what it is for and what to press.
 *
 * Arguments (app handler):
 * 0: Map display <DISPLAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_display] call tacbft_app_airspace_fnc_app
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]]];

([_display, "AIRSPACE"] call EFUNC(flight,page)) params ["_body", "_vehicle", "_area", "_bottom"];
[AIRSPACE_APP] call EFUNC(flight,live);
if (isNull _body) exitWith {};

_area params ["_x0", "_y", "_w"];
([] call EFUNC(tacpad,theme)) params ["", "_ink", "", "_line"];
private _muted = ["muted"] call EFUNC(tacpad,theme);
private _pad = PAD * HOST_W;
private _padY = PAD * HOST_H;
private _rowH = KV_ROW_H;
private _filter = FILTERS select GVAR(filterAt);

// SAID IN PLAIN WORDS AT THE TOP (user, 2026-12-24: "I don't know what the
// airspace app does ... it doesn't do anything"): what it is for and what to
// press, wrapped at the one size, never set smaller.
private _fnc_say = {
    params ["_text", "_colour"];
    private _said = "";
    private _lines = [];
    {
        private _with = [_said + " " + _x, _x] select (_said isEqualTo "");
        if (_said isNotEqualTo "" && {([_with, false] call EFUNC(tacpad,textWidth)) > _w}) then {
            _lines pushBack _said;
            _said = _x;
        } else {
            _said = _with;
        };
    } forEach (_text splitString " ");
    if (_said isNotEqualTo "") then {_lines pushBack _said};
    {
        [_body, [_x0, _y, _w, _rowH], _x, _colour, KV_TEXT, false, "left", false, "", false] call EFUNC(tacpad,drawText);
        _y = _y + _rowH;
    } forEach _lines;
};
[AIRSPACE_NOTE, _muted] call _fnc_say;
_y = _y + _padY;

private _all = [_vehicle] call FUNC(rows);
private _rows = _all select {
    switch (_filter) do {
        case FILTER_KEEP_OUT: {_x # ROW_KEEP_OUT};
        case FILTER_CONFLICT: {_x # ROW_CONFLICT};
        default {true};
    }
};

[_body, [_x0, _y, _w], [["YOUR HEIGHT", [SAY_ALT, (getPosATL _vehicle) # 2] call EFUNC(flight,say)]], 1] call EFUNC(tacpad_apps,kvRow);
_y = _y + _rowH + _padY;

// --- the conflict, and the way out ---------------------------------------------------
{
    if !(_x # ROW_CONFLICT) then {continue};
    private _ways = (_x # ROW_ADVICE) splitString ",";
    private _boxH = (count _ways + 1) * _rowH;
    [_body, [_x0, _y, _w, _boxH], FLIGHT_RED, RULE_THICK] call EFUNC(tacpad,drawFrame);
    [_body, [_x0 + _pad, _y, _w - 2 * _pad, _rowH], format ["INSIDE %1", _x # ROW_LABEL], FLIGHT_RED, KV_TEXT, true] call EFUNC(tacpad,drawText);
    {
        [_body, [_x0 + _pad, _y + (_forEachIndex + 1) * _rowH, _w - 2 * _pad, _rowH], trim _x, _ink, KV_TEXT, true] call EFUNC(tacpad,drawText);
    } forEach _ways;
    _y = _y + _boxH + _padY;
} forEach (_rows select [0, 1]);

// --- the measures -----------------------------------------------------------------------
private _footH = 2 * (([TEXT_LABEL] call EFUNC(tacpad,textH)) + 3 * _padY);
private _room = (floor ((_bottom - _footH - _y) / _rowH)) max 1;
// NOTHING DRAWN: the list is the side's air controls, so with none there is
// nothing to list, pick, show or ask for - and it says how to make one.
if (_all isEqualTo []) then {
    [AIRSPACE_NONE_NOTE, _ink] call _fnc_say;
};
if (_all isNotEqualTo [] && {_rows isEqualTo []}) then {
    [_body, [_x0, _y, _w, _rowH], format ["NO %1", _filter], _muted, KV_TEXT] call EFUNC(tacpad,drawText);
};
{
    private _id = _x # ROW_ID;
    private _colour = [_ink, FLIGHT_RED] select (_x # ROW_CONFLICT);
    if (_id isEqualTo GVAR(picked)) then {
        [_body, [_x0, _y, _w, _rowH], [_ink # 0, _ink # 1, _ink # 2, PICK_ALPHA]] call EFUNC(tacpad,drawFill);
    };
    private _where = if (_x # ROW_INSIDE) then {"INSIDE"} else {[SAY_DIST, _x # ROW_DISTANCE] call EFUNC(flight,say)};
    [_body, [_x0, _y, _w * COL_BAND, _rowH], _x # ROW_LABEL, _colour, KV_TEXT, true] call EFUNC(tacpad,drawText);
    [_body, [_x0 + _w * COL_BAND, _y, _w * (COL_WHERE - COL_BAND), _rowH], _x # ROW_BAND, _colour, KV_TEXT] call EFUNC(tacpad,drawText);
    [_body, [_x0 + _w * COL_WHERE, _y, _w * (1 - COL_WHERE), _rowH], _where, _colour, KV_TEXT, false, "right"] call EFUNC(tacpad,drawText);
    [_body, [_x0, _y + _rowH - RULE_THIN * pixelH, _w, RULE_THIN * pixelH], _line] call EFUNC(tacpad,drawFill);
    private _hit = [_body, [_x0, _y, _w, _rowH], {
        params ["_ctrl"];
        private _pressed = _ctrl getVariable [QGVAR(id), ""];
        GVAR(picked) = [_pressed, ""] select (_pressed isEqualTo GVAR(picked));
        {[AIRSPACE_APP] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
    }] call EFUNC(tacpad,drawHit);
    _hit setVariable [QGVAR(id), _id];
    _y = _y + _rowH;
} forEach (_rows select [0, _room]);

// --- the buttons ---------------------------------------------------------------------------
private _at = _rows findIf {(_x # ROW_ID) isEqualTo GVAR(picked)};
private _picked = _rows param [_at, []];
if (_at < 0) then {_picked = []};
private _there = _picked isNotEqualTo [];
private _set = {
    params ["_ctrl"];
    (_ctrl getVariable [QEGVAR(tacpad_apps,pageData), []]) params ["_name", "_value"];
    missionNamespace setVariable [_name, _value];
    {[AIRSPACE_APP] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
};
private _footY = [_body, [_x0, _bottom - _footH + _padY, _w], [
    [format ["FILTER: %1", _filter], "line", [{}, _set] select (_all isNotEqualTo []), [QGVAR(filterAt), (GVAR(filterAt) + 1) mod count FILTERS], AIRSPACE_FILTER_HELP],
    ["NEXT", "line", [{}, _set] select (_rows isNotEqualTo []), [QGVAR(picked), (_rows param [(_at + 1) mod ((count _rows) max 1), [""]]) # 0], AIRSPACE_NEXT_HELP]
]] call EFUNC(flight,buttons);
[_body, [_x0, _footY, _w], [
    ["MAP", "line", [{}, {
        params ["_ctrl"];
        [_ctrl getVariable [QEGVAR(tacpad_apps,pageData), []]] call EFUNC(flight,mapTo);
    }] select _there, _picked param [ROW_EDGE, []], AIRSPACE_MAP_HELP],
    ["REQUEST", "line", [{}, {
        params ["_ctrl"];
        [[] call EFUNC(flight,aircraft), _ctrl getVariable [QEGVAR(tacpad_apps,pageData), ""]] call FUNC(request);
    }] select _there, _picked param [ROW_LABEL, ""], AIRSPACE_REQUEST_HELP]
]] call EFUNC(flight,buttons);
