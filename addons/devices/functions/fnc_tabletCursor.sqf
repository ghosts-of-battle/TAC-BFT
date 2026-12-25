#include "script_component.hpp"
/*
 * Author: YonV
 * The tablet's readout over the map's foot (docs/new/PLAN_ATAK_STYLE.md step
 * 4), in two groups (user, 2026-12-12): you on the left - own grid, altitude,
 * heading, speed - and on the right the cursor: the grid under the cursor at own grid's precision, the ground's elevation
 * there in metres, and the bearing (degrees / mils) and range (metres) to it
 * from own position. Dashes while the mouse is off the map; bearing and range
 * are dashes too while the GPS has no fix.
 *
 * BUILT ONCE, WRITTEN IN PLACE. The cells' controls are made when the strip
 * is first drawn (and again after a scheme change, FUNC(tabletTick)); after
 * that only a value that changed is rewritten, so it can follow the mouse
 * (the map's MouseMoving, FUNC(tabletChrome)) as well as the row tick.
 *
 * Arguments:
 * 0: The tablet dialog <DISPLAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_display] call tacbft_devices_fnc_tabletCursor
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]]];
if (isNull _display) exitWith {};

private _body = (_display getVariable [QGVAR(rowBodies), createHashMap]) getOrDefault ["cursor", controlNull];
if (isNull _body) exitWith {};
private _keys = _display getVariable [QGVAR(rowKeys), createHashMap];

private _text = +(["barText"] call EFUNC(tacpad,theme));
_text set [3, 1];
// You, then the cursor: MF_CURSOR_GROUP cells each.
private _cells = MF_CURSOR_CELLS;

// --- the cells, once ---------------------------------------------------------
if ((_keys getOrDefault ["cursor", ""]) isEqualTo "") then {
    _keys set ["cursor", "built"];
    {ctrlDelete _x} forEach (allControls _display select {(ctrlParentControlsGroup _x) isEqualTo _body});
    (ctrlPosition _body) params ["", "", "_w", "_h"];
    private _pad = _w * TABLET_GAP / TABLET_DESIGN_W;
    private _gapW = _w * MF_CURSOR_GAP_K;
    private _unit = 0;
    {_unit = _unit + (_x # 2)} forEach _cells;
    _unit = (_w - _gapW) / _unit;
    private _cx = 0;
    private _fontH = [] call EFUNC(tacpad,fontH);
    private _mute = [_text # 0, _text # 1, _text # 2, CURSOR_MUTE_ALPHA];
    private _values = createHashMap;
    {
        _x params ["_key", "_label", "_share"];
        private _cellW = _share * _unit;
        if (_forEachIndex isEqualTo MF_CURSOR_GROUP) then {_cx = _cx + _gapW};
        // The label's own width (user, 2026-12-13: every label wrapped), the value
        // the rest. The label's box is the whole cell, so nothing in it wraps.
        private _labelW = _pad + (_label getTextWidth [FONT_LABEL_BOLD, _fontH]) + TEXT_SIDES / 2 + CURSOR_LABEL_AIR_PX * pixelW;
        [_body, [_cx + _pad, 0, _cellW - _pad, _h], _label, _mute, TEXT_BODY, true, "left", false, "", true] call EFUNC(tacpad,drawText);
        _values set [_key, [_body, [_cx + _labelW, 0, _cellW - _labelW - _pad, _h], CURSOR_NONE, _text, TEXT_BODY, true, "left", false, FONT_MONO, true] call EFUNC(tacpad,drawText)];
        _cx = _cx + _cellW;
    } forEach _cells;
    _body setVariable [QGVAR(cursorValues), _values];
    _body setVariable [QGVAR(cursorShown), createHashMap];
};

// --- what the cursor is on ---------------------------------------------------
private _map = _display displayCtrl IDC_TABLET_MAP;
getMousePosition params ["_mx", "_my"];
(ctrlPosition _map) params ["_cx", "_cy", "_cw", "_ch"];
private _now = createHashMapFromArray (_cells apply {[_x # 0, CURSOR_NONE]});
private _unit = call CBA_fnc_currentUnit;
private _ride = vehicle _unit;
private _ownAt = getPosASL _unit;
_now set ["ownGrid", [_ownAt] call FUNC(overlayGrid)];
_now set ["alt", format ["%1 M", round (_ownAt # 2)]];
_now set ["hdg", format ["%1%2", [round (getDir _ride) % DEGREES_PER_CIRCLE, BEARING_DIGITS] call CBA_fnc_formatNumber, DEGREE_SIGN]];
_now set ["spd", format ["%1 KM/H", round abs speed _ride]];
if (_mx >= _cx && _mx <= _cx + _cw && _my >= _cy && _my <= _cy + _ch) then {
    private _at = _map ctrlMapScreenToWorld [_mx, _my];
    _now set ["grid", [[_at # 0, _at # 1, 0]] call FUNC(overlayGrid)];
    _now set ["elev", format ["%1 M", round getTerrainHeightASL _at]];

    private _own = getPosASL (call CBA_fnc_currentUnit);
    private _bearing = round (_own getDir _at) % DEGREES_PER_CIRCLE;
    _now set ["brg", format [
        "%1%2 / %3",
        [_bearing, BEARING_DIGITS] call CBA_fnc_formatNumber,
        DEGREE_SIGN,
        [round (_bearing * MILS_PER_CIRCLE / DEGREES_PER_CIRCLE), MILS_DIGITS] call CBA_fnc_formatNumber
    ]];
    _now set ["rng", format ["%1 M", round (_own distance2D _at)]];
};

// --- only what changed is written -------------------------------------------
private _values = _body getVariable [QGVAR(cursorValues), createHashMap];
private _shown = _body getVariable [QGVAR(cursorShown), createHashMap];
{
    if (_y isNotEqualTo (_shown getOrDefault [_x, ""])) then {
        _shown set [_x, _y];
        [_values getOrDefault [_x, controlNull], _y, _text, TEXT_BODY, true, "left", false, FONT_MONO, true] call EFUNC(tacpad,retext);
    };
} forEach _now;
