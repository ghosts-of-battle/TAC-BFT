#include "script_component.hpp"
/*
 * Author: YonV
 * DRONES - AIR PICTURE, after the MCS Radar app's air picture: every drone in
 * the air the side's sensors have, in the tacpad theme.
 *
 * SOURCES. Nothing here is computed; each row says where it came from.
 *   RADAR  with Military Container Systems loaded, every drone the side's MCS
 *          masts see (tacbft_compat_mcs_fnc_picture): MCS's track number, its
 *          friend-or-foe, jam state and frequency; range, bearing, height,
 *          speed and heading read off the drone.
 *   RX     the intrusion suite's receiver sweep (EFUNC(hacking,scannerRead),
 *          the same reading the tile and the handset show): the nearest
 *          unmanned hostile contact - range, bearing and airframe only. It is
 *          not matched to a radar track; both can show the same drone.
 *
 * LEFT    TRACKS - one row per track, a tag chip (HOSTILE in the accent,
 *         FRIEND green, UNKNOWN yellow, JAMMED framed in the accent, KILLED
 *         muted); a row picks it. Under it MASTS - the side's masts, on the
 *         air or stowed, and how far each is.
 * RIGHT   the bearing scope (the player in the centre, north up, rings at the
 *         receiver's warning distances; the picked track framed), then the
 *         picked track's card: RANGE, BEARING, ALTITUDE, SPEED, HEADING, FREQ
 *         and GRID (the player's grid figures, tacbft_devices_fnc_overlayGrid).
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
 * [_body, _rect, _ctx] call tacbft_tacpad_apps_fnc_appDronesAir
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_rect", [0, 0, 0, 0], [[]], 4], ["_ctx", createHashMap, [createHashMap]]];

private _rowH = _ctx get "rowH";
_rect params ["_x0", "_y0", "_w0", "_h0"];

private _ground = ["ground"] call EFUNC(tacpad,theme);
private _ink = ["ink"] call EFUNC(tacpad,theme);
private _accent = ["accent"] call EFUNC(tacpad,theme);
private _line = ["line"] call EFUNC(tacpad,theme);
private _muted = ["muted"] call EFUNC(tacpad,theme);
private _dim = ["dim"] call EFUNC(tacpad,theme);
private _green = ["swatchGreen"] call EFUNC(tacpad,theme);
private _yellow = ["swatchYellow"] call EFUNC(tacpad,theme);

private _pad = PAD * HOST_W;
private _padY = PAD * HOST_H;

// ------------------------------------------------------------- the rows ---
// [id, label, iff, jam state, range m, bearing deg, height m (-1 unknown),
//  km/h (-1), heading (-1), MHz (0), source, airframe, mast name]
private _tracks = [];
private _masts = [];
private _mcs = !isNil QEFUNC(compat_mcs,picture);
if (_mcs) then {
    ([] call EFUNC(compat_mcs,picture)) params ["", "_m", "_t"];
    _masts = _m;
    {
        _x params ["_d", "_iff", "_jam", "_mast", "_mhz", "_number"];
        _tracks pushBack [
            format ["T-%1", _number], format ["T-%1", _number], _iff, _jam,
            player distance2D _d, player getDir _d, (getPos _d) select 2, speed _d, getDir _d, _mhz,
            "RADAR", toUpper getText (configOf _d >> "displayName"), _mast getVariable ["mcs_callsign", ""]
        ];
    } forEach _t;
};

private _rx = !isNil QEFUNC(hacking,scannerRead) && {[player] call EFUNC(hacking,hasScanner)};
if (_rx) then {
    ([] call EFUNC(hacking,scannerRead)) params [["_state", 0], ["_dist", 0], ["_dir", 0], "", "", "", "", ["_tag", ""]];
    if (_state > 0) then {
        _tracks pushBack ["RX", "RX", DRONES_IFF_HOSTILE, "", _dist, _dir, -1, -1, -1, 0, "RX", toUpper _tag, ""];
    };
};

private _pickId = uiNamespace getVariable [QGVAR(dronesAirPick), ""];
private _iPick = _tracks findIf {(_x select 0) isEqualTo _pickId};
if (_iPick < 0 && {_tracks isNotEqualTo []}) then {
    _iPick = 0;
    uiNamespace setVariable [QGVAR(dronesAirPick), (_tracks select 0) select 0];
};

private _fnc_tag = {
    params ["_iff", "_jam"];
    switch (true) do {
        case (_jam isEqualTo DRONES_MCS_HARD): {["KILLED", _muted, false]};
        case (_jam isEqualTo DRONES_MCS_SOFT): {["JAMMED", _accent, true]};
        case (_iff isEqualTo DRONES_IFF_HOSTILE): {["HOSTILE", _accent, false]};
        case (_iff isEqualTo DRONES_IFF_FRIEND): {["FRIEND", _green, false]};
        default {["UNKNOWN", _yellow, false]};
    };
};

private _leftW = (_w0 - _pad) * PAGE_SPLIT_DRONES;
private _rightX = _x0 + _leftW + _pad;
private _rightW = _x0 + _w0 - _rightX;

// --------------------------------------------------------------- TRACKS ---
private _hostile = {(_x select 2) isEqualTo DRONES_IFF_HOSTILE} count _tracks;
private _mastsH = [0, (_rowH * ((count _masts) + 2.5)) min (_h0 * 0.35)] select (_masts isNotEqualTo []);
private _sourceNote = switch (true) do {
    case (_mcs && _rx): {"RADAR + RX"};
    case (_mcs): {"RADAR"};
    case (_rx): {"RX"};
    default {"NO SENSOR"};
};
([_body, [_x0, _y0, _leftW, _h0 - _mastsH], "TRACKS", format ["%1 - %2 HOSTILE - %3", count _tracks, _hostile, _sourceNote]] call FUNC(appPagePanel)) params ["_lx", "_ly", "_lw", "_lh"];

if (_tracks isEqualTo []) then {
    private _why = switch (true) do {
        case (!_mcs && !_rx): {"No receiver, and no MCS radar on this server."};
        case (_mcs && {(_masts findIf {_x select 1}) < 0}): {"No mast of your side on the air."};
        default {"Nothing in the air."};
    };
    [_body, [_lx + _pad, _ly + _padY, _lw - 2 * _pad, _rowH], _why, _dim, TEXT_BODY] call EFUNC(tacpad,drawText);
};

private _itemH = _rowH * 2;
private _fit = (floor (_lh / _itemH)) min DRONES_AIR_ROWS;
private _chipW = _lw * 0.3;
{
    if (_forEachIndex >= _fit) then {break};
    _x params ["_id", "_label", "_iff", "_jam", "_range", "", "_alt", "_kmh", "", "", "_source", "_airframe"];
    private _ry = _ly + _forEachIndex * _itemH;
    private _picked = _forEachIndex isEqualTo _iPick;
    if (_picked) then {
        [_body, [_lx, _ry, _lw, _itemH], _ink] call EFUNC(tacpad,drawFill);
    };
    private _text = [_ink, _ground] select _picked;
    [_body, [_lx + _pad, _ry, _lw - _chipW - 2 * _pad, _rowH], format ["%1  %2", _label, _airframe], _text, TEXT_BODY, true] call EFUNC(tacpad,drawText);

    ([_iff, _jam] call _fnc_tag) params ["_word", "_rgba", "_framed"];
    private _chip = [_lx + _lw - _chipW - _pad, _ry + _rowH * 0.1, _chipW, _rowH * 0.8];
    if (_framed) then {
        [_body, _chip, _rgba, RULE_THIN] call EFUNC(tacpad,drawFrame);
        [_body, _chip, _word, _rgba, TEXT_LABEL, true, "center", true] call EFUNC(tacpad,drawText);
    } else {
        [_body, _chip, _rgba] call EFUNC(tacpad,drawFill);
        [_body, _chip, _word, _ground, TEXT_LABEL, true, "center", true] call EFUNC(tacpad,drawText);
    };

    private _facts = [format ["%1 KM", (_range / DRONES_M_PER_KM) toFixed 1]];
    if (_alt >= 0) then {_facts pushBack format ["%1 M", round _alt]};
    if (_kmh >= 0) then {_facts pushBack format ["%1 KM/H", round _kmh]};
    _facts pushBack _source;
    [_body, [_lx + _pad, _ry + _rowH, _lw - 2 * _pad, _rowH], _facts joinString " - ", [_muted, _ground] select _picked, TEXT_LABEL, false, "left", false, FONT_MONO] call EFUNC(tacpad,drawText);
    [_body, [_lx, _ry + _itemH - RULE_THIN * pixelH, _lw, RULE_THIN * pixelH], _line] call EFUNC(tacpad,drawFill);

    private _hit = [_body, [_lx, _ry, _lw, _itemH], {
        params ["_ctrl"];
        uiNamespace setVariable [QGVAR(dronesAirPick), _ctrl getVariable [QGVAR(pageData), ""]];
        {["drones"] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
    }] call EFUNC(tacpad,drawHit);
    _hit setVariable [QGVAR(pageData), _id];
} forEach _tracks;

// ---------------------------------------------------------------- MASTS ---
if (_masts isNotEqualTo []) then {
    private _online = {_x select 1} count _masts;
    ([_body, [_x0, _y0 + _h0 - _mastsH + _padY, _leftW, _mastsH - _padY], "MASTS", format ["%1 IN NETWORK - %2 ONLINE", count _masts, _online]] call FUNC(appPagePanel)) params ["_mx", "_my", "_mw", "_mh"];
    {
        _x params ["_m", "_on", "", "_name"];
        private _ry = _my + _forEachIndex * _rowH;
        if (_ry + _rowH > _my + _mh) then {break};
        [_body, [_mx + _pad, _ry, _mw * 0.4, _rowH], _name, _ink, TEXT_LABEL, true, "left", false, FONT_MONO] call EFUNC(tacpad,drawText);
        [_body, [_mx + _mw * 0.4, _ry, _mw * 0.3, _rowH], ["STOWED", "ONLINE"] select _on, [_muted, _green] select _on, TEXT_LABEL, true, "left", true] call EFUNC(tacpad,drawText);
        [_body, [_mx + _mw * 0.7, _ry, _mw * 0.3 - _pad, _rowH], format ["%1 KM", ((player distance2D _m) / DRONES_M_PER_KM) toFixed 1], _muted, TEXT_LABEL, false, "right", false, FONT_MONO] call EFUNC(tacpad,drawText);
    } forEach _masts;
};

// ---------------------------------------------------------------- scope ---
// Square on screen: a height in y-units is that many pixels, and the width
// that matches it is the same pixels in x-units.
private _labelH = [TEXT_LABEL] call EFUNC(tacpad,textH);
private _scopeH = _h0 * 0.5;
private _ry = (((_scopeH - _labelH - _padY) min (_rightW / pixelW * pixelH)) / 2) max 0;
private _rx = _ry * pixelW / pixelH;
private _cx = _rightX + _rightW / 2;
private _cy = _y0 + _labelH + _ry;

[_body, [_cx - _rx, _y0, 2 * _rx, _labelH], "N", _muted, TEXT_LABEL, true, "center"] call EFUNC(tacpad,drawText);
[_body, [_cx, _cy - _ry, RULE_THIN * pixelW, 2 * _ry], _line] call EFUNC(tacpad,drawFill);
[_body, [_cx - _rx, _cy, 2 * _rx, RULE_THIN * pixelH], _line] call EFUNC(tacpad,drawFill);

private _dotW = DRONES_SCOPE_DOT_PX * pixelW;
private _dotH = DRONES_SCOPE_DOT_PX * pixelH;
{
    private _k = (_x / DRONES_SCOPE_RANGE_M) min 1;
    for "_i" from 0 to (DRONES_SCOPE_DOTS - 1) do {
        private _a = 360 * _i / DRONES_SCOPE_DOTS;
        [_body, [_cx + (sin _a) * _k * _rx - _dotW / 2, _cy - (cos _a) * _k * _ry - _dotH / 2, _dotW, _dotH], _muted] call EFUNC(tacpad,drawFill);
    };
    [_body, [_cx + _pad, _cy - _k * _ry, _rx, _labelH], format ["%1 KM", _x / DRONES_M_PER_KM], _muted, TEXT_LABEL] call EFUNC(tacpad,drawText);
} forEach DRONES_SCOPE_RINGS;

private _selfW = DRONES_SCOPE_SELF_PX * pixelW;
private _selfH = DRONES_SCOPE_SELF_PX * pixelH;
[_body, [_cx - _selfW / 2, _cy - _selfH / 2, _selfW, _selfH], _ink] call EFUNC(tacpad,drawFill);

// Every track at its bearing and range (past the edge it sits on the edge).
{
    _x params ["", "", "_iff", "_jam", "_range", "_brg"];
    private _k = (_range / DRONES_SCOPE_RANGE_M) min 1;
    private _px = _cx + (sin _brg) * _k * _rx;
    private _py = _cy - (cos _brg) * _k * _ry;
    private _rgba = ([_iff, _jam] call _fnc_tag) select 1;
    private _mw = DRONES_SCOPE_CONTACT_PX * pixelW;
    private _mh = DRONES_SCOPE_CONTACT_PX * pixelH;
    [_body, [_px - _mw / 2, _py - _mh / 2, _mw, _mh], _rgba] call EFUNC(tacpad,drawFill);
    if (_forEachIndex isEqualTo _iPick) then {
        private _fw = DRONES_SCOPE_PICK_PX * pixelW;
        private _fh = DRONES_SCOPE_PICK_PX * pixelH;
        [_body, [_px - _fw / 2, _py - _fh / 2, _fw, _fh], _ink, RULE_THIN] call EFUNC(tacpad,drawFrame);
    };
} forEach _tracks;

// ----------------------------------------------------------------- card ---
private _cardY = _y0 + _scopeH + _padY;
if (_iPick < 0) exitWith {};
(_tracks select _iPick) params ["", "_label", "_iff", "_jam", "_range", "_brg", "_alt", "_kmh", "_hdg", "_mhz", "_source", "_airframe", "_mastName"];
([_iff, _jam] call _fnc_tag) params ["_word", "_rgba"];
([_body, [_rightX, _cardY, _rightW, _y0 + _h0 - _cardY], format ["%1 - %2", _label, _word], _source] call FUNC(appPagePanel)) params ["_kx", "_ky", "_kw"];

private _sub = [_airframe, _source, _mastName] select {_x isNotEqualTo ""};
[_body, [_kx + _pad, _ky, _kw - 2 * _pad, _rowH], _sub joinString " - ", _muted, TEXT_LABEL, false, "left", true] call EFUNC(tacpad,drawText);

private _at = (getPosATL player) getPos [_range, _brg];
private _grid = if (isNil QEFUNC(devices,overlayGrid)) then {mapGridPosition _at} else {([_at] call EFUNC(devices,overlayGrid)) select 0};
private _unknown = "-";
[_body, [_kx + _pad, _ky + _rowH, _kw - 2 * _pad], [
    ["RANGE", format ["%1 KM", (_range / DRONES_M_PER_KM) toFixed 1], _rgba],
    ["BEARING", format ["%1 DEG", [round _brg, DRONES_BRG_DIGITS] call CBA_fnc_formatNumber], _rgba],
    ["ALTITUDE", [_unknown, format ["%1 M", round _alt]] select (_alt >= 0)],
    ["SPEED", [_unknown, format ["%1 KM/H", round _kmh]] select (_kmh >= 0)],
    ["HEADING", [_unknown, format ["%1 DEG", [round _hdg, DRONES_BRG_DIGITS] call CBA_fnc_formatNumber]] select (_hdg >= 0)],
    ["FREQ", [_unknown, format ["%1 MHZ", round _mhz]] select (_mhz > 0)],
    ["GRID", _grid]
], DRONES_CARD_COLS] call FUNC(kvRow);
