#include "script_component.hpp"
/*
 * Author: YonV
 * HEIGHT SHADING (user, 2026-12-24: "That's something definitely we want for
 * the pilots"; a layer, "Default off, but able to turn on"). Tints the map by
 * the height of the ground, low to high, under every other mark. The game's
 * map is not restyled: this is a see-through layer on top of it.
 *
 * THE GROUND IN CELLS. The ground is read (getTerrainHeightASL) at the centre
 * of square cells on a grid fixed to the world, its cell the smallest of
 * HEIGHT_STEPS that gives no more than HEIGHT_CELLS across the map's width.
 * A read is kept per cell size, so panning reads only the new edge. Sea
 * (below 0 m) is not tinted.
 *
 * THE BANDS run from the lowest to the highest ground in view, HEIGHT_BANDS of
 * them, green through yellow to tan: what the shading shows is where the high
 * ground is on the map in front of you. Each band is one filled triangle list,
 * rebuilt only when the view's cells change, so a frame costs one draw a band.
 *
 * Arguments:
 * 0: Map control <CONTROL>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_map] call tacbft_bft_fnc_drawHeight
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]]];

if ((["", LAYER_HEIGHT] call FUNC(layerShow)) isEqualTo SHOW_NO) exitWith {};

// The screen's corners in the world, not the control's: a map in a controls
// group reports its position in the group, and the map clips its own drawing.
private _tl = _map ctrlMapScreenToWorld [safeZoneX, safeZoneY];
private _br = _map ctrlMapScreenToWorld [safeZoneX + safeZoneW, safeZoneY + safeZoneH];
private _viewW = (_br # 0) - (_tl # 0);
if (_viewW <= 0) exitWith {};

// None small enough (-1): the largest step.
private _step = HEIGHT_STEPS select (HEIGHT_STEPS findIf {_viewW / _x <= HEIGHT_CELLS});

// The cells in view, by their index on the world grid (y grows north).
private _ix0 = floor ((_tl # 0) / _step) max 0;
private _ix1 = ceil ((_br # 0) / _step) min ceil (worldSize / _step);
private _iy0 = floor ((_br # 1) / _step) max 0;
private _iy1 = ceil ((_tl # 1) / _step) min ceil (worldSize / _step);

private _key = [_step, _ix0, _ix1, _iy0, _iy1];
if (_key isNotEqualTo GVAR(heightKey)) then {
    GVAR(heightKey) = _key;
    if (GVAR(heightStep) isNotEqualTo _step) then {
        GVAR(heightStep) = _step;
        GVAR(heightCells) = createHashMap;
    };
    private _cells = GVAR(heightCells);
    private _seen = [];
    private _lo = 1e9;
    private _hi = -1e9;
    for "_ix" from _ix0 to _ix1 - 1 do {
        for "_iy" from _iy0 to _iy1 - 1 do {
            private _cell = _ix * HEIGHT_GRID_KEY + _iy;
            private _h = _cells getOrDefaultCall [_cell, {getTerrainHeightASL [(_ix + 0.5) * _step, (_iy + 0.5) * _step]}, true];
            if (_h >= 0) then {
                _seen pushBack [_ix, _iy, _h];
                _lo = _lo min _h;
                _hi = _hi max _h;
            };
        };
    };
    // One triangle list a band: two triangles a cell.
    private _bands = [];
    for "_b" from 1 to HEIGHT_BANDS do {_bands pushBack []};
    private _span = (_hi - _lo) max HEIGHT_SPAN_MIN;
    {
        _x params ["_ix", "_iy", "_h"];
        private _band = floor (HEIGHT_BANDS * (_h - _lo) / _span) min (HEIGHT_BANDS - 1);
        private _x0 = _ix * _step;
        private _y0 = _iy * _step;
        private _x1 = _x0 + _step;
        private _y1 = _y0 + _step;
        (_bands select _band) append [[_x0, _y0, 0], [_x1, _y0, 0], [_x1, _y1, 0], [_x0, _y0, 0], [_x1, _y1, 0], [_x0, _y1, 0]];
    } forEach _seen;
    GVAR(heightBands) = _bands;
    // A cell store past its cap starts again: a long flight would otherwise
    // keep every cell it ever saw.
    if (count _cells > HEIGHT_CELLS_MAX) then {GVAR(heightCells) = createHashMap};
};

{
    if (_x isNotEqualTo []) then {
        _map drawTriangle [_x, (HEIGHT_COLOURS select _forEachIndex) + [HEIGHT_ALPHA], HEIGHT_FILL];
    };
} forEach GVAR(heightBands);
