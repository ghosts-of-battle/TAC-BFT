#include "script_component.hpp"
/*
 * Author: YonV
 * The EW app's SPECTRUM tab (the MCS SPECTRUM screen's place, our data): the
 * spectrum where he stands across the whole width - a bar per band, its
 * height the noise above the floor, his own jammer's bands in the accent, a
 * band an emitter is heard on in accentText, clear in green; a tick at the
 * MHz of each heard emitter and, while he transmits targeted, a line at his
 * tuned MHz - the legend under it, then DETECTED: the side's ES tracks,
 * strongest first, as many as fit.
 *
 * A DETECTED row aims a spot jammer at the track or tunes a targeted one to it
 * (FUNC(jamSet) "track" / "freq", as the old EA list did); otherwise it puts
 * the map on the track (FUNC(showOnMap)).
 *
 * Also drawn by the JAMMING app (tacbft_tacpad_apps), on its own frame.
 *
 * Arguments:
 * 0: App body <CONTROL>
 * 1: Top y <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_body, 0.05] call tacbft_ew_fnc_appSpectrum
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_top", 0, [0]]];

if (isNull _body) exitWith {};

private _ink = ["ink"] call EFUNC(tacpad,theme);
private _accent = ["accent"] call EFUNC(tacpad,theme);
private _accentText = ["accentText"] call EFUNC(tacpad,theme);
private _muted = ["muted"] call EFUNC(tacpad,theme);
private _dim = ["dim"] call EFUNC(tacpad,theme);
private _line = ["line"] call EFUNC(tacpad,theme);
private _green = ["swatchGreen"] call EFUNC(tacpad,theme);
private _rowH = ROW_H * EGVAR(tacpad,textScale) * EGVAR(tacpad,uiScale) * HOST_H;
(ctrlPosition _body) params ["", "", "_w", "_h"];
private _pad = PAD * HOST_W;
private _padY = PAD * HOST_H;

GVAR(mine) params ["", "_tracks", "", "_spectrum", "_kit"];
private _isr = _kit param [3, false];
private _view = [] call FUNC(jamView);
private _jammedBands = _view get "jammedBands";
private _heardBands = _tracks apply {_x select 1};

// --- THE GRAPH ------------------------------------------------------------------
private _graphH = (_h - _top) * SPECTRUM_GRAPH_SHARE;
([_body, [_pad, _top, _w - 2 * _pad, _graphH], "SPECTRUM", "NOISE ABOVE FLOOR, WHERE YOU STAND"] call EFUNC(tacpad_apps,appPagePanel)) params ["_gx", "_gy", "_gw", "_gh"];
private _legendY = _gy + _gh - _rowH - _padY;
private _barsTop = _gy + _padY + _rowH;
private _barsH = (_legendY - _rowH * 2 - _padY - _barsTop) max 0;
private _baseY = _barsTop + _barsH;
private _slotW = _gw / ((count _spectrum) max 1);

// Where a frequency sits along a band's ranges, 0 to 1.
private _fnc_frac = {
    params ["_ranges", "_mhz"];
    private _span = 0;
    private _below = 0;
    {
        _x params ["_lo", "_hi"];
        _span = _span + _hi - _lo;
        if (_mhz > _hi) then {_below = _below + _hi - _lo} else {_below = _below + ((_mhz - _lo) max 0)};
    } forEach _ranges;
    _below / (_span max 1)
};
{
    _x params ["_b", "_noise", "_floor"];
    private _rise = (_noise - _floor) max 0;
    private _colour = switch (true) do {
        case (_b in _jammedBands): {_accent};
        case (_b in _heardBands): {_accentText};
        default {_green};
    };
    private _slotX = _gx + _forEachIndex * _slotW;
    private _bh = (_barsH * ((_rise / SPECTRUM_SPAN_DB) min 1)) max (SPECTRUM_BAR_MIN_PX * pixelH);
    private _bx = _slotX + _slotW * SPECTRUM_BAR_INSET;
    private _bw = _slotW * (1 - 2 * SPECTRUM_BAR_INSET);
    [_body, [_bx, _barsTop, _bw, _barsH], _line, RULE_THIN] call EFUNC(tacpad,drawFrame);
    [_body, [_bx, _baseY - _bh, _bw, _bh], _colour] call EFUNC(tacpad,drawFill);

    private _ranges = [_b] call EFUNC(rf,bandMhz);
    private _tickH = _rowH * SPECTRUM_TICK_ROWS;
    {
        if ((_x select 1) isNotEqualTo _b) then {continue};
        private _tx0 = _bx + _bw * ([_ranges, _x param [11, 0]] call _fnc_frac);
        [_body, [_tx0, _baseY - _tickH, SPECTRUM_TICK_PX * pixelW, _tickH], _ink] call EFUNC(tacpad,drawFill);
    } forEach _tracks;
    if ((_view get "onAir") && (_view get "targeted") && {_b isEqualTo (_view get "band")} && {(_view get "freq") > 0}) then {
        private _tx0 = _bx + _bw * ([_ranges, _view get "freq"] call _fnc_frac);
        [_body, [_tx0, _barsTop, SPECTRUM_TICK_PX * pixelW, _barsH], _accent] call EFUNC(tacpad,drawFill);
    };

    private _span = if (_ranges isEqualTo []) then {""} else {
        format ["%1-%2 MHZ", (_ranges select 0) select 0, (_ranges select -1) select 1]
    };
    [_body, [_slotX, _gy + _padY, _slotW, _rowH], format ["+%1 DB", round _rise], [_muted, _ink] select (_rise > 0), TEXT_LABEL, _rise > 0, "center", false, FONT_MONO] call EFUNC(tacpad,drawText);
    [_body, [_slotX, _baseY, _slotW, _rowH], _b, _ink, TEXT_BODY, true, "center", true] call EFUNC(tacpad,drawText);
    [_body, [_slotX, _baseY + _rowH, _slotW, _rowH], _span, _muted, TEXT_LABEL, false, "center", false, FONT_MONO] call EFUNC(tacpad,drawText);
} forEach _spectrum;

private _legendW = _gw / SPECTRUM_LEGEND_ITEMS;
private _swatchW = _rowH * SPECTRUM_SWATCH * pixelW / pixelH;
{
    _x params ["_colour", "_text"];
    private _lx0 = _gx + _pad + _forEachIndex * _legendW;
    [_body, [_lx0, _legendY + _rowH * SPECTRUM_SWATCH_INSET, _swatchW, _rowH * SPECTRUM_SWATCH], _colour] call EFUNC(tacpad,drawFill);
    [_body, [_lx0 + _swatchW + _pad, _legendY, _legendW - _swatchW - 2 * _pad, _rowH], _text, _ink, TEXT_LABEL, true] call EFUNC(tacpad,drawText);
} forEach [[_accent, "YOUR JAMMER"], [_accentText, "EMITTER HEARD"], [_green, "CLEAR"], [_ink, "EMITTER MHZ"]];

// --- DETECTED: the side's ES tracks, strongest first -----------------------------
private _listTop = _top + _graphH + _padY * PANEL_GAP_PADS;
([_body, [_pad, _listTop, _w - 2 * _pad, (_h - _listTop - _padY) max 0], "DETECTED",
    format ["%1 TRACK%2", count _tracks, ["S", ""] select (count _tracks == 1)]] call EFUNC(tacpad_apps,appPagePanel)) params ["_dx", "_dy", "_dw", "_dh"];
private _y = _dy + _padY;
if (_tracks isEqualTo []) exitWith {
    [_body, [_dx + _pad, _y, _dw - 2 * _pad, _rowH], "NOTHING HEARD - NO EMITTER IN REACH OF YOUR SIDE'S SETS", _dim, TEXT_BODY] call EFUNC(tacpad,drawText);
};

// [dBm, index] pairs: sorting the tracks themselves would compare their
// mixed-type fields on a tie.
private _keys = [];
{_keys pushBack [_x select 2, _forEachIndex]} forEach _tracks;
_keys sort false;
private _hasJammer = _view get "hasJammer";
private _bottom = _dy + _dh - _padY;
{
    if (_y + _rowH > _bottom) exitWith {
        [_body, [_dx + _pad, _bottom - _rowH, _dw - 2 * _pad, _rowH], format ["%1 MORE - SEE INTERCEPT", count _keys - _forEachIndex], _muted, TEXT_LABEL, true, "right"] call EFUNC(tacpad,drawText);
    };
    private _t = _tracks select (_x select 1);
    _t params ["_id", "_b", "_dbm", "", "", "_fix", "", "", "", "_cuts", "", ["_mhz", 0]];
    private _target = (_view get "onAir") && {((_view get "mode") isEqualTo MODE_SPOT && _id isEqualTo (_view get "track")) || {(_view get "targeted") && _mhz isEqualTo (_view get "freq")}};
    private _barX = _dx + _dw * DETECTED_BAR_AT;
    private _barW = _dw * DETECTED_BAR_W;
    private _fill = (((_dbm - DBM_BAR_MIN) / (DBM_BAR_MAX - DBM_BAR_MIN)) max 0) min 1;
    [_body, [_dx + _pad, _y, _barX - _dx - 2 * _pad, _rowH], format ["%1  %2  %3 MHZ  %4", _id, _b, [_mhz] call FUNC(mhzText), [_t, _isr] call FUNC(classShown)], [_ink, _accent] select _target, TEXT_BODY, true, "left", false, FONT_MONO] call EFUNC(tacpad,drawText);
    [_body, [_barX, _y + _rowH * BAR_TRACK, _barW, _rowH * (1 - 2 * BAR_TRACK)], _line] call EFUNC(tacpad,drawFill);
    [_body, [_barX, _y + _rowH * BAR_TRACK, _barW * _fill, _rowH * (1 - 2 * BAR_TRACK)], [_green, _accent] select (_b in _jammedBands)] call EFUNC(tacpad,drawFill);
    [_body, [_barX + _barW, _y, _dx + _dw - _pad - _barX - _barW, _rowH], format ["%1 DBM", _dbm], _ink, TEXT_BODY, false, "right", false, FONT_MONO] call EFUNC(tacpad,drawText);
    [_body, [_dx, _y + _rowH - RULE_THIN * pixelH, _dw, RULE_THIN * pixelH], _line] call EFUNC(tacpad,drawFill);

    private _at = if (_fix isNotEqualTo []) then {_fix} else {(_cuts param [count _cuts - 1, [[0, 0]]]) select 0};
    private _change = switch (true) do {
        case (!_hasJammer): {[]};
        case ((_view get "mode") isEqualTo MODE_SPOT): {["track", _id]};
        case ((_view get "targeted") && {_b in VEHICLE_BANDS}): {["freq", _id]};
        default {[]};
    };
    private _hit = [_body, [_dx, _y, _dw, _rowH], {
        params ["_ctrl"];
        (_ctrl getVariable [QGVAR(data), []]) params [["_change", []], ["_at", []]];
        if (_change isNotEqualTo []) then {
            [player, [_change]] call FUNC(jamSet);
        } else {
            [_at] call FUNC(showOnMap);
        };
    }] call EFUNC(tacpad,drawHit);
    _hit setVariable [QGVAR(data), [_change, _at]];
    _y = _y + _rowH;
} forEach _keys;
