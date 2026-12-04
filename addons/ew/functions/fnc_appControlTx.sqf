#include "script_component.hpp"
/*
 * Author: YonV
 * CONTROL's TRANSMITTER panel (FUNC(appControl)), top to bottom:
 *
 *   the power switch  a ring of dots with the power glyph in it - the accent
 *                     on the air, accentText switched on but held off it,
 *                     muted switched off. A press switches the transmitter
 *                     (jamSet "on"), exactly as the old EA switch did.
 *   the state word    TRANSMITTING / STANDBY / AUTO STANDBY / THERMAL
 *                     CUTOUT / BATTERY FLAT, then "MODE - what it is aimed
 *                     at", then device id, host and what AUTO is doing
 *   the dial          north up, the pattern drawn on it (omni rings or the
 *                     sector's wedge at its azimuth), with the pattern,
 *                     output and duty beside it
 *   power system      BATTERY and HEAT bars, then state, source, fuel, in /
 *                     out, net and cooling (tacbft_tacpad_apps_fnc_kvRow)
 *
 * Without a jammer: the ring dim, NO JAMMER, and the one thing to do.
 *
 * Arguments:
 * 0: App body <CONTROL>
 * 1: The panel's content rectangle [x, y, w, h] <ARRAY>
 * 2: His jammer (FUNC(jamView)) <HASHMAP>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_body, _rect, _view] call tacbft_ew_fnc_appControlTx
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_rect", [0, 0, 0, 0], [[]], 4], ["_view", createHashMap, [createHashMap]]];

_rect params ["_lx", "_ly", "_lw"];

private _ink = ["ink"] call EFUNC(tacpad,theme);
private _accent = ["accent"] call EFUNC(tacpad,theme);
private _accentText = ["accentText"] call EFUNC(tacpad,theme);
private _muted = ["muted"] call EFUNC(tacpad,theme);
private _dim = ["dim"] call EFUNC(tacpad,theme);
private _line = ["line"] call EFUNC(tacpad,theme);
private _green = ["swatchGreen"] call EFUNC(tacpad,theme);
private _rowH = ROW_H * EGVAR(tacpad,textScale) * EGVAR(tacpad,uiScale) * HOST_H;
private _pad = PAD * HOST_W;
private _padY = PAD * HOST_H;

private _has = _view get "hasJammer";
private _on = _view get "on";
private _onAir = _view get "onAir";
private _cutout = _view get "cutout";
private _flat = _view get "flat";
private _mode = _view get "mode";
private _colour = switch (true) do {
    case (!_has): {_dim};
    case (_onAir): {_accent};
    case (_on): {_accentText};
    default {_muted};
};

// --- THE POWER SWITCH ----------------------------------------------------------
private _y = _ly + _padY * 2;
private _ry = (_rowH * CONTROL_RING_ROWS) min ((_lw / 2 - _pad) * pixelH / pixelW);
private _rx = _ry * pixelW / pixelH;
private _cx = _lx + _lw / 2;
private _cy = _y + _ry;
[_body, [_cx, _cy], _ry, _colour, CONTROL_RING_DOTS, CONTROL_RING_DOT_PX] call FUNC(drawRing);
[_body, [_cx, _cy], _ry * CONTROL_GLYPH_K, _colour, CONTROL_GLYPH_DOTS, CONTROL_GLYPH_DOT_PX, [CONTROL_GLYPH_GAP, DEGREES_FULL - CONTROL_GLYPH_GAP]] call FUNC(drawRing);
private _strokeW = CONTROL_GLYPH_PX * pixelW;
[_body, [_cx - _strokeW / 2, _cy - _ry * CONTROL_GLYPH_TOP, _strokeW, _ry * (CONTROL_GLYPH_TOP - CONTROL_GLYPH_FOOT)], _colour] call EFUNC(tacpad,drawFill);
if (_has) then {
    private _hit = [_body, [_cx - _rx, _cy - _ry, 2 * _rx, 2 * _ry], {
        params ["_ctrl"];
        [player, [_ctrl getVariable [QGVAR(data), []]]] call FUNC(jamSet);
    }] call EFUNC(tacpad,drawHit);
    _hit setVariable [QGVAR(data), ["on", !_on]];
};
_y = _cy + _ry + _padY * 2;

// --- THE STATE WORD and the two lines under it ----------------------------------
private _stateColour = switch (true) do {
    case (_onAir): {_accent};
    case (_has && _on): {_accentText};
    default {_ink};
};
[_body, [_lx, _y, _lw, _rowH * CONTROL_STATE_ROWS], _view get "stateText", _stateColour, TEXT_DISPLAY, true, "center"] call EFUNC(tacpad,drawText);
_y = _y + _rowH * CONTROL_STATE_ROWS;

if (!_has) exitWith {
    [_body, [_lx + _pad, _y, _lw - 2 * _pad, _rowH], "Crew a vehicle with an EW jammer module in its cargo", _muted, TEXT_LABEL, false, "center"] call EFUNC(tacpad,drawText);
};

[_body, [_lx, _y, _lw, _rowH], format ["%1 %2 %3", toUpper _mode, MIDDOT, _view get "what"], _ink, TEXT_BODY, true, "center"] call EFUNC(tacpad,drawText);
_y = _y + _rowH;
private _host = toUpper getText (configOf objectParent player >> "displayName");
[_body, [_lx + _pad, _y, _lw - 2 * _pad, _rowH], ([_view get "devId", _host, _view get "autoText"] select {_x isNotEqualTo ""}) joinString format [" %1 ", MIDDOT], _muted, TEXT_LABEL, false, "center"] call EFUNC(tacpad,drawText);
_y = _y + _rowH + _padY * 2;
[_body, [_lx + _pad, _y, _lw - 2 * _pad, RULE_THIN * pixelH], _line] call EFUNC(tacpad,drawFill);
_y = _y + _padY * 2;

// --- THE COVERAGE DIAL ----------------------------------------------------------
private _labelH = [TEXT_LABEL] call EFUNC(tacpad,textH);
private _dy = (_rowH * CONTROL_DIAL_ROWS) min ((_lw / 4) * pixelH / pixelW);
private _dx = _dy * pixelW / pixelH;
private _dcx = _lx + _pad * 2 + _dx;
private _dcy = _y + _labelH + _dy;
[_body, [_dcx - _dx, _y, 2 * _dx, _labelH], "N", _muted, TEXT_LABEL, true, "center"] call EFUNC(tacpad,drawText);
[_body, [_dcx, _dcy - _dy, RULE_THIN * pixelW, 2 * _dy], _line] call EFUNC(tacpad,drawFill);
[_body, [_dcx - _dx, _dcy, 2 * _dx, RULE_THIN * pixelH], _line] call EFUNC(tacpad,drawFill);
[_body, [_dcx, _dcy], _dy, _muted] call FUNC(drawRing);

private _sector = (_view get "pattern") isEqualTo PATTERN_SECTOR && {_mode in [MODE_BARRAGE, MODE_SPOT, MODE_SWEEP]};
private _cover = [_muted, _colour] select _on;
if (_sector) then {
    private _az = _view get "azimuth";
    private _dotW = RING_DOT_PX * pixelW;
    private _dotH = RING_DOT_PX * pixelH;
    for "_a" from (_az - SECTOR_WIDTH_DEG / 2) to (_az + SECTOR_WIDTH_DEG / 2) step CONTROL_WEDGE_STEP do {
        for "_k" from 1 to CONTROL_WEDGE_DOTS do {
            private _f = _k / CONTROL_WEDGE_DOTS;
            [_body, [_dcx + (sin _a) * _f * _dx - _dotW / 2, _dcy - (cos _a) * _f * _dy - _dotH / 2, _dotW, _dotH], _cover] call EFUNC(tacpad,drawFill);
        };
    };
} else {
    {
        [_body, [_dcx, _dcy], _dy * _x, _cover] call FUNC(drawRing);
    } forEach CONTROL_DIAL_OMNI;
};
private _selfW = CONTROL_SELF_PX * pixelW;
private _selfH = CONTROL_SELF_PX * pixelH;
[_body, [_dcx - _selfW / 2, _dcy - _selfH / 2, _selfW, _selfH], _ink] call EFUNC(tacpad,drawFill);

// Beside the dial: the pattern, its azimuth or reach, the output and duty.
private _watts = (10 ^ ((_view get "dBm") / 10)) / MW_PER_W;
private _dutyFrac = DUTY_STEPS param [_view get "duty", 1];
private _factX = _dcx + _dx + _pad * 2;
private _factW = _lx + _lw - _pad - _factX;
private _facts = [
    [["OMNI", format ["SECTOR %1%2", SECTOR_WIDTH_DEG, DEGREE_SIGN]] select _sector, _ink, TEXT_TITLE, true],
    [[format ["PATTERN %1 ALL ROUND", MIDDOT], format ["AZIMUTH %1 %2 +%3 DB", _view get "azText", MIDDOT, SECTOR_GAIN_DB]] select _sector, _muted, TEXT_LABEL, false],
    [format ["%1 W", round _watts], _ink, TEXT_TITLE, true],
    [format ["%1 DBM %2 DUTY %3%4 %2 MEAN %5 W", _view get "dBm", MIDDOT, round (_dutyFrac * PERCENT), "%", round (_watts * _dutyFrac)], _muted, TEXT_LABEL, false]
];
if (_mode in [MODE_GPS, MODE_SPOOF]) then {
    _facts pushBack [format ["COVERAGE %1 M", round (_view get "radius")], _ink, TEXT_BODY, true];
};
private _fy = _y + _labelH;
{
    _x params ["_text", "_c", "_size", "_bold"];
    [_body, [_factX, _fy, _factW, _rowH], _text, _c, _size, _bold] call EFUNC(tacpad,drawText);
    _fy = _fy + _rowH;
} forEach _facts;
_y = (_dcy + _dy) max _fy;
_y = _y + _padY * 2;

// --- POWER SYSTEM: BATTERY and HEAT, then the figures ---------------------------
private _fnc_bar = {
    params ["_k", "_frac", "_c", "_v"];
    private _barX = _lx + _lw * CONTROL_BAR_AT;
    private _barW = _lw * CONTROL_BAR_W;
    private _barY = _y + _rowH * BAR_TRACK;
    private _barH = _rowH * (1 - 2 * BAR_TRACK);
    [_body, [_lx + _pad, _y, _barX - _lx - _pad, _rowH], _k, _muted, TEXT_LABEL, true, "left", true] call EFUNC(tacpad,drawText);
    [_body, [_barX, _barY, _barW, _barH], _line] call EFUNC(tacpad,drawFill);
    [_body, [_barX, _barY, _barW * ((_frac max 0) min 1), _barH], _c] call EFUNC(tacpad,drawFill);
    [_body, [_barX + _barW, _y, _lx + _lw - _pad - _barX - _barW, _rowH], _v, _ink, TEXT_LABEL, true, "right", false, FONT_MONO] call EFUNC(tacpad,drawText);
    _y = _y + _rowH;
};
private _wh = _view get "wh";
private _whFull = _view get "whFull";
private _heat = _view get "heat";
private _charge = _wh / (_whFull max 1);
["BATTERY", _charge, [[_green, _accentText] select (_charge < BATTERY_LOW_FRAC), _accent] select _flat, format ["%1 / %2 WH", _wh, _whFull]] call _fnc_bar;
private _heatColour = switch (true) do {
    case (_cutout): {_accent};
    case (_heat >= HEAT_HOT): {_accentText};
    default {_green};
};
["HEAT", _heat / HEAT_CUTOUT, _heatColour, format ["%1%2", _heat, "%"]] call _fnc_bar;
_y = _y + _padY;

private _state = switch (true) do {
    case (_view get "tx"): {"ON AIR"};
    case (!_on): {"OFF AIR"};
    case (_cutout): {"CUT OUT"};
    case (_flat): {"BATTERY FLAT"};
    default {"AUTO STANDBY"};
};
private _wIn = _view get "wIn";
private _wDraw = _view get "wDraw";
private _netW = _wIn - _wDraw;
private _net = switch (true) do {
    case (_netW > 0): {format ["+%1 W CHARGING", _netW]};
    case (_netW < 0): {format ["%1 W DRAINING", _netW]};
    case (_wh >= _whFull): {"0 W - FULL"};
    default {"0 W - IDLE"};
};
private _cooling = switch (true) do {
    case (_cutout): {["CUTOUT", _accent]};
    case (_heat >= HEAT_HOT): {["HOT", _accentText]};
    default {["NORMAL", _ink]};
};
[_body, [_lx + _pad, _y, _lw - 2 * _pad], [
    ["STATE", _state, [_ink, _accent] select (_view get "tx")],
    ["SOURCE", ["BATTERY", "GENERATOR"] select (_view get "gen")],
    ["GEN FUEL", format ["%1%2", _view get "fuel", "%"]],
    ["IN / OUT", format ["%1 W / %2 W", _wIn, _wDraw]],
    ["NET", _net, [_ink, _accentText] select (_netW < 0)],
    ["COOLING", _cooling select 0, _cooling select 1]
], 2] call EFUNC(tacpad_apps,kvRow);
