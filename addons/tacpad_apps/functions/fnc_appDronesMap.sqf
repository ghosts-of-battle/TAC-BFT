#include "script_component.hpp"
/*
 * Author: YonV
 * DRONES - MAP's column (the map itself is the host's, left of it; see
 * FUNC(appDrones)), after the MCS UAV station's right-hand column:
 *
 *   OWN DRONES  one row per drone on the side (FUNC(appDronesData)): its
 *               name and link word, then height, speed, distance and task.
 *               A row picks the drone, as a click on its symbol does.
 *   THE CARD    the picked drone: task, a stat grid - ALT, SPEED, HEADING,
 *               BATT, DIST and its video MHz (MCS's, one number with ES) or
 *               its RF link quality - the Drone40 MODE row on a Drone40, and
 *               the buttons: CONNECT / DISCONNECT, FLY (take control),
 *               CAMERA, ADD WAYPOINT, GO TO, ORBIT, LASE, RTB, MARK TARGET.
 *               ADD WAYPOINT and GO TO arm a click on the map; the armed one
 *               is drawn as an alarm, and the line under the buttons says what
 *               the next click does. A dead CONNECT has the gate's reason.
 *
 * Every press goes through FUNC(appDronesAction) and the devices' gate, as
 * CAMERA's buttons do.
 *
 * Arguments:
 * 0: Body <CONTROL>
 * 1: Panel rectangle [x, y, w, h] <ARRAY>
 * 2: Board context (FUNC(appDrones)) <HASHMAP>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_body, _rect, _ctx] call tacbft_tacpad_apps_fnc_appDronesMap
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_rect", [0, 0, 0, 0], [[]], 4], ["_ctx", createHashMap, [createHashMap]]];

private _fleet = _ctx get "fleet";
private _pick = _ctx get "pick";
private _rowH = _ctx get "rowH";
_rect params ["_x0", "_y0", "_w0", "_h0"];

private _ground = ["ground"] call EFUNC(tacpad,theme);
private _ink = ["ink"] call EFUNC(tacpad,theme);
private _accent = ["accent"] call EFUNC(tacpad,theme);
private _line = ["line"] call EFUNC(tacpad,theme);
private _muted = ["muted"] call EFUNC(tacpad,theme);
private _dim = ["dim"] call EFUNC(tacpad,theme);

private _pad = PAD * HOST_W;
private _padY = PAD * HOST_H;
private _btnH = _rowH * 1.2;
private _armed = uiNamespace getVariable [QGVAR(dronesMapMode), ""];

private _fnc_bad = {
    params ["_word"];
    _word in ["LOST", "NO RF", "KILLED"] || {(_word select [0, 3]) isEqualTo "JAM"}
};

// ---------------------------------------------------------- OWN DRONES ---
// The list takes what the card leaves, at most half the column.
private _cardRow = _fleet findIf {(_x select 0) isEqualTo _pick};
private _itemH = _rowH * 2;
private _listH = ((count _fleet max 1) * _itemH + _rowH * 2) min (_h0 * 0.45);
([_body, [_x0, _y0, _w0, _listH], "OWN DRONES", format ["%1 DRONE%2", count _fleet, ["S", ""] select (count _fleet isEqualTo 1)]] call FUNC(appPagePanel)) params ["_lx", "_ly", "_lw", "_lh"];

if (_fleet isEqualTo []) then {
    [_body, [_lx + _pad, _ly + _padY, _lw - 2 * _pad, _rowH], "No drones up on your side.", _dim, TEXT_BODY] call EFUNC(tacpad,drawText);
};

private _fit = floor (_lh / _itemH) max 1;
{
    if (_forEachIndex >= _fit) then {break};
    _x params ["_uav", "_name", "_word", "", "", "_task"];
    private _ry = _ly + _forEachIndex * _itemH;
    private _picked = _uav isEqualTo _pick;
    if (_picked) then {
        [_body, [_lx, _ry, _lw, _itemH], _ink] call EFUNC(tacpad,drawFill);
    };
    private _text = [_ink, _ground] select _picked;
    private _bad = [_word] call _fnc_bad;
    [_body, [_lx + _pad, _ry, _lw * 0.65, _rowH], _name, _text, TEXT_BODY, true] call EFUNC(tacpad,drawText);
    [_body, [_lx + _lw * 0.65, _ry, _lw * 0.35 - _pad, _rowH], _word, [_text, _accent] select _bad, TEXT_LABEL, _bad, "right", true] call EFUNC(tacpad,drawText);
    [
        _body, [_lx + _pad, _ry + _rowH, _lw - 2 * _pad, _rowH],
        format ["%1 M - %2 KM/H - %3 M - %4", round ((getPos _uav) select 2), round speed _uav, round (player distance2D _uav), _task],
        [_muted, _ground] select _picked, TEXT_LABEL, false, "left", false, FONT_MONO
    ] call EFUNC(tacpad,drawText);
    [_body, [_lx, _ry + _itemH - RULE_THIN * pixelH, _lw, RULE_THIN * pixelH], _line] call EFUNC(tacpad,drawFill);

    private _hit = [_body, [_lx, _ry, _lw, _itemH], {
        params ["_ctrl"];
        uiNamespace setVariable [QGVAR(dronesPick), _ctrl getVariable [QGVAR(pageData), objNull]];
        {["drones"] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
    }] call EFUNC(tacpad,drawHit);
    _hit setVariable [QGVAR(pageData), _uav];
} forEach _fleet;

// --------------------------------------------------------------- CARD ----
private _cy = _y0 + _listH + _padY * 2;
private _cardH = _y0 + _h0 - _cy;
if (_cardRow < 0) exitWith {
    ([_body, [_x0, _cy, _w0, _cardH], "NO DRONE PICKED"] call FUNC(appPagePanel)) params ["_kx", "_ky", "_kw"];
    [_body, [_kx + _pad, _ky + _padY, _kw - 2 * _pad, _rowH], "Click a drone on the map or in the list.", _muted, TEXT_BODY] call EFUNC(tacpad,drawText);
};

(_fleet select _cardRow) params [
    "_uav", "_name", "_word", "_q", "_batt", "_task", "_mine", "", "_can", "", ["_why", ""], ["_lasing", false],
    "", ["_mode", ""], "", ["_mhz", 0]
];
([_body, [_x0, _cy, _w0, _cardH], _name, _word] call FUNC(appPagePanel)) params ["_kx", "_ky", "_kw", "_kh"];

private _y = _ky + _padY;
[_body, [_kx + _pad, _y, _kw - 2 * _pad, _rowH], _task, [_muted, _ink] select _mine, TEXT_LABEL, _mine, "left", true] call EFUNC(tacpad,drawText);
_y = _y + _rowH;

private _linkValue = if (_mhz > 0) then {format ["%1 MHZ", round _mhz]} else {
    if (_q < 0) then {"-"} else {format ["%1%2", round (_q * PERCENT), "%"]}
};
private _bad = [_word] call _fnc_bad;
_y = _y + ([_body, [_kx + _pad, _y, _kw - 2 * _pad], [
    ["ALT", format ["%1 M", round ((getPos _uav) select 2)]],
    ["SPEED", format ["%1 KM/H", round speed _uav]],
    ["HEADING", format ["%1 DEG", [round getDir _uav, DRONES_BRG_DIGITS] call CBA_fnc_formatNumber]],
    ["BATT", format ["%1%2", round (_batt * PERCENT), "%"]],
    ["DIST", format ["%1 M", round (player distance2D _uav)]],
    [["LINK", "FREQ"] select (_mhz > 0), _linkValue, _bad]
], DRONES_CARD_COLS] call FUNC(kvRow)) + _padY;

// ------------------------------------------------------------ buttons ----
private _linkLost = _q >= 0 && _q < DRONE_LINK_LOST;
private _order = _mine && !_linkLost;
private _fnc_act = {
    params ["_ctrl"];
    (_ctrl getVariable [QGVAR(pageData), []]) params ["_action", "_uav", ["_arg", ""]];
    [_action, _uav, _arg] call FUNC(appDronesAction);
    {["drones"] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
};

// THE DRONE40 MODE ROW, as CAMERA draws it: one segment per mode.
if (_mode isNotEqualTo "") then {
    private _modeLive = (_mine || _can) && !_linkLost;
    private _segW = (_kw - _pad * (count DRONES_MODES + 1)) / (count DRONES_MODES);
    {
        _x params ["_id", "_label"];
        [
            _body, [_kx + _pad + _forEachIndex * (_segW + _pad), _y, _segW, _btnH], _label,
            ["line", "fill"] select (_id isEqualTo _mode),
            [{}, _fnc_act] select _modeLive,
            ["mode", _uav, _id]
        ] call FUNC(appPageButton);
    } forEach DRONES_MODES;
    _y = _y + _btnH + _padY;
};

private _buttons = [
    [["CONNECT", "DISCONNECT"] select _mine, ["connect", "disconnect"] select _mine, _mine || {_can && !_linkLost}, "fill"],
    ["FLY", "control", _order, "line"],
    ["CAMERA", "camera", true, "line"],
    ["ADD WAYPOINT", "wp", _order, ["line", "alarm"] select (_armed isEqualTo DRONES_MODE_WP)],
    ["GO TO", "goto", _order, ["line", "alarm"] select (_armed isEqualTo DRONES_MODE_GOTO)],
    ["ORBIT", "orbit", _order, "line"],
    [["LASE", "LASE OFF"] select _lasing, "lase", _order, ["line", "alarm"] select _lasing],
    ["RTB", "rtb", _order, "line"],
    ["MARK TARGET", "mark", true, "line"]
];
private _btnW = (_kw - _pad * (DRONES_BTN_PER_ROW + 1)) / DRONES_BTN_PER_ROW;
{
    _x params ["_label", "_action", "_live", "_style"];
    private _col = _forEachIndex % DRONES_BTN_PER_ROW;
    private _row = floor (_forEachIndex / DRONES_BTN_PER_ROW);
    [
        _body, [_kx + _pad + _col * (_btnW + _pad), _y + _row * (_btnH + _padY), _btnW, _btnH], _label,
        _style,
        [{}, _fnc_act] select _live,
        [_action, _uav]
    ] call FUNC(appPageButton);
} forEach _buttons;
_y = _y + (ceil (count _buttons / DRONES_BTN_PER_ROW)) * (_btnH + _padY);

// What the next click on the map does - or why CONNECT is dead.
private _say = switch (true) do {
    case (_armed isEqualTo DRONES_MODE_GOTO): {["GO TO - CLICK THE MAP. RIGHT CLICK CANCELS.", _accent]};
    case (_armed isEqualTo DRONES_MODE_WP): {["ADD WAYPOINT - CLICK THE MAP. RIGHT CLICK CANCELS.", _accent]};
    case (!_can && !_mine && _why isNotEqualTo ""): {[_why, _muted]};
    default {["CLICK A DRONE ON THE MAP TO PICK IT.", _dim]};
};
[_body, [_kx + _pad, _y, _kw - 2 * _pad, KV_ROW_H], _say select 0, _say select 1, KV_TEXT, _armed isNotEqualTo ""] call EFUNC(tacpad,drawText);
