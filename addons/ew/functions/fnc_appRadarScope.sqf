#include "script_component.hpp"
/*
 * Author: YonV
 * RADAR's scope (FUNC(appRadar)) - the MCS air picture drawn with fills, as an
 * app cannot host a map control of its own (tacbft_devices dialog.hpp). North
 * up, the player in the centre, RADAR_RINGS rings across the first of
 * RADAR_RANGES_M that holds every track and mast:
 *
 *   masts   a square, ink on the air and dim stowed, its name, and on the
 *           air a ring at its range, kept inside the scope
 *   tracks  a mark at its bearing and range from the player - friend green,
 *           hostile the accent, unknown yellow - ringed in the accent when
 *           jammed or killed, framed when picked, its number beside it. A
 *           press picks it (GVAR(radarPick)).
 *
 * The legend runs under the scope.
 *
 * Arguments:
 * 0: App body <CONTROL>
 * 1: The panel's content rectangle [x, y, w, h] <ARRAY>
 * 2: Tracks, as tacbft_compat_mcs_fnc_picture gives them <ARRAY>
 * 3: Masts, as tacbft_compat_mcs_fnc_picture gives them <ARRAY>
 * 4: The picked drone <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_body, _rect, _tracks, _masts, _pick] call tacbft_ew_fnc_appRadarScope
 *
 * Public: No
 */

params [
    ["_body", controlNull, [controlNull]],
    ["_rect", [0, 0, 0, 0], [[]], 4],
    ["_tracks", [], [[]]],
    ["_masts", [], [[]]],
    ["_pick", objNull, [objNull]]
];

_rect params ["_left", "_top", "_w", "_h"];

private _ink = ["ink"] call EFUNC(tacpad,theme);
private _accent = ["accent"] call EFUNC(tacpad,theme);
private _muted = ["muted"] call EFUNC(tacpad,theme);
private _dim = ["dim"] call EFUNC(tacpad,theme);
private _line = ["line"] call EFUNC(tacpad,theme);
private _green = ["swatchGreen"] call EFUNC(tacpad,theme);
private _yellow = ["swatchYellow"] call EFUNC(tacpad,theme);
private _rowH = ROW_H * EGVAR(tacpad,textScale) * EGVAR(tacpad,uiScale) * HOST_H;
private _pad = PAD * HOST_W;
private _padY = PAD * HOST_H;
private _labelH = [TEXT_LABEL] call EFUNC(tacpad,textH);

// Square on screen, as big as the panel allows above the legend.
private _areaH = _h - _labelH - _rowH - _padY * 3;
private _ry = ((_areaH min ((_w - 2 * _pad) * pixelH / pixelW)) / 2) max 0;
private _rx = _ry * pixelW / pixelH;
private _cx = _left + _w / 2;
private _cy = _top + _padY + _labelH + _ry;

// The range: the first step that holds everything on it.
private _far = 0;
{_far = _far max (player distance2D (_x select 0))} forEach _tracks;
{_far = _far max (player distance2D (_x select 0))} forEach _masts;
private _ranges = RADAR_RANGES_M;
private _range = _ranges param [_ranges findIf {_x >= _far}, _ranges select -1];

[_body, [_cx - _rx, _top + _padY, 2 * _rx, _labelH], "N", _muted, TEXT_LABEL, true, "center"] call EFUNC(tacpad,drawText);
[_body, [_cx, _cy - _ry, RULE_THIN * pixelW, 2 * _ry], _line] call EFUNC(tacpad,drawFill);
[_body, [_cx - _rx, _cy, 2 * _rx, RULE_THIN * pixelH], _line] call EFUNC(tacpad,drawFill);
for "_i" from 1 to RADAR_RINGS do {
    private _k = _i / RADAR_RINGS;
    [_body, [_cx, _cy], _ry * _k, _muted] call FUNC(drawRing);
    [_body, [_cx + _pad, _cy - _k * _ry, _rx, _labelH], format ["%1 KM", (_range * _k / M_PER_KM) toFixed KM_DECIMALS], _muted, TEXT_LABEL, false, "left", false, FONT_MONO] call EFUNC(tacpad,drawText);
};

// Where a thing sits on the scope; past the edge it sits on the edge.
private _fnc_at = {
    params ["_obj"];
    private _k = ((player distance2D _obj) / _range) min 1;
    private _dir = player getDir _obj;
    [_cx + (sin _dir) * _k * _rx, _cy - (cos _dir) * _k * _ry]
};
private _fnc_label = {
    params ["_px", "_py", "_text", "_colour"];
    [_body, [_px + _pad, _py - _labelH / 2, _rx, _labelH], _text, _colour, TEXT_LABEL, true, "left", false, FONT_MONO] call EFUNC(tacpad,drawText);
};

// --- MASTS ------------------------------------------------------------------------
private _mastW = RADAR_MAST_PX * pixelW;
private _mastH = RADAR_MAST_PX * pixelH;
{
    _x params ["_m", "_on", "_mRange", "_name"];
    ([_m] call _fnc_at) params ["_px", "_py"];
    if (_on) then {
        [_body, [_px, _py], _ry * _mRange / _range, _line, RING_DOTS, RING_DOT_PX, [0, DEGREES_FULL], [_cx, _cy, _ry]] call FUNC(drawRing);
    };
    [_body, [_px - _mastW / 2, _py - _mastH / 2, _mastW, _mastH], [_dim, _ink] select _on] call EFUNC(tacpad,drawFill);
    [_px, _py, _name, [_dim, _muted] select _on] call _fnc_label;
} forEach _masts;

// --- TRACKS -----------------------------------------------------------------------
private _markW = RADAR_MARK_PX * pixelW;
private _markH = RADAR_MARK_PX * pixelH;
{
    _x params ["_d", "_iff", "_jam", "", "", "_n"];
    ([_d] call _fnc_at) params ["_px", "_py"];
    private _colour = switch (_iff) do {
        case MCS_IFF_FRIEND: {_green};
        case MCS_IFF_HOSTILE: {_accent};
        default {_yellow};
    };
    private _mark = [_px - _markW / 2, _py - _markH / 2, _markW, _markH];
    if (_jam in [MCS_JAM_SOFT, MCS_JAM_HARD]) then {
        [_body, [_px, _py], RADAR_JAM_RING_PX * pixelH, _accent, RADAR_JAM_DOTS] call FUNC(drawRing);
    };
    [_body, _mark, _colour] call EFUNC(tacpad,drawFill);
    if (_d isEqualTo _pick) then {
        [_body, [_px - _markW, _py - _markH, 2 * _markW, 2 * _markH], _ink, RULE_THICK] call EFUNC(tacpad,drawFrame);
    };
    [_px, _py, format ["T%1", [_n, RADAR_TRACK_DIGITS] call CBA_fnc_formatNumber], _colour] call _fnc_label;
    private _hit = [_body, [_px - _markW, _py - _markH, 2 * _markW, 2 * _markH], {
        params ["_ctrl"];
        GVAR(radarPick) = _ctrl getVariable [QGVAR(data), objNull];
        [] call FUNC(appRedraw);
    }] call EFUNC(tacpad,drawHit);
    _hit setVariable [QGVAR(data), _d];
} forEach _tracks;

// The player.
private _selfW = RADAR_SELF_PX * pixelW;
private _selfH = RADAR_SELF_PX * pixelH;
[_body, [_cx - _selfW / 2, _cy - _selfH / 2, _selfW, _selfH], _ink] call EFUNC(tacpad,drawFill);

// --- THE LEGEND -------------------------------------------------------------------
private _legendY = _top + _h - _rowH - _padY;
private _items = [[_green, "FRIEND"], [_yellow, "UNKNOWN"], [_accent, "HOSTILE"], [_ink, "MAST"], [_line, "MAST RANGE"]];
private _itemW = (_w - 2 * _pad) / (count _items + 1);
{
    _x params ["_c", "_text"];
    private _ix = _left + _pad + _forEachIndex * _itemW;
    [_body, [_ix, _legendY + (_rowH - _markH) / 2, _markW, _markH], _c] call EFUNC(tacpad,drawFill);
    [_body, [_ix + _markW + _pad, _legendY, _itemW - _markW - _pad, _rowH], _text, _ink, TEXT_LABEL, true] call EFUNC(tacpad,drawText);
} forEach _items;
private _jx = _left + _pad + count _items * _itemW;
[_body, [_jx + _markW / 2, _legendY + _rowH / 2], RADAR_JAM_RING_PX * pixelH, _accent, RADAR_JAM_DOTS] call FUNC(drawRing);
[_body, [_jx + _markW + _pad, _legendY, _itemW - _markW - _pad, _rowH], "JAMMED", _ink, TEXT_LABEL, true] call EFUNC(tacpad,drawText);
