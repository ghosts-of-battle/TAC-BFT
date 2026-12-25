#include "script_component.hpp"
/*
 * Author: YonV
 * The tablet's screen cut into its rows (docs/new/PLAN_ATAK_STYLE.md, screen
 * zones - MAP FIRST, the tablet's one design): the device bar, the
 * notification line, the live tiles (while on, 2026-12-24), the map and the
 * net row, top to bottom, and the hint
 * strip on the frame's key edge. Pure: the same screen always answers the same
 * rows, so the layout at open and the tick that redraws them can both ask.
 *
 * THE MAP AREA IS THE HOST. It is what is handed to the shell as the rectangle
 * the suite draws in. The map runs to the screen's edges with no border; the
 * hint strip stands between it and the key edge (right, or along the bottom on
 * the flight frame, under the net row). The readout lies over the map's foot, the map's whole
 * width. Everything else floats over the map (FUNC(mfBuild)).
 *
 * THE SCREEN SITS IN A RECESS. Every row is inset TABLET_RECESS design px from
 * the hole on all four sides; the band round them is the recess, dark, no
 * light rim (user, 2026-10-21: "there is a light line around the screen that
 * needs to go away"). Nothing reaches the bezel.
 *
 * THE RECESS HAS ROUND CORNERS (user, 2026-10-23: "on all devices on the
 * outside dark border add a slight roundness to the corners"): the hole's
 * corners are cut round in the frame texture, and the band, drawn above the
 * frame, would square them off again - so its four straight bands stop a
 * corner's width short of each corner, and a quarter-round piece fills each
 * corner (FUNC(tabletChrome)), clear outside its arc where the frame shows.
 *
 * Arguments:
 * 0: Screen rectangle [x, y, w, h] <ARRAY>
 * 1: The hole's corner radius [w, h] (optional, default none) <ARRAY>
 * 2: The key edge, "right" or "bottom" <STRING> (optional, default "right")
 *
 * Return Value:
 * Rows <HASHMAP>: bar, notify, map, cursor, hints, nets, the recess bands
 * recessT / recessB / recessL / recessR and its corners cornerTL / cornerTR /
 * cornerBL / cornerBR (rects [x, y, w, h]), gapX / gapY (the design's air, in
 * screen units) <NUMBER>
 *
 * Example:
 * private _rows = [_screenPos] call tacbft_devices_fnc_tabletRows
 *
 * Public: No
 */

params [["_screen", [0, 0, 0, 0], [[]], 4], ["_corner", [0, 0], [[]], 2], ["_stripEdge", "right", [""]]];

_screen params ["_sx", "_sy", "_sw", "_sh"];
_corner params ["_cw", "_ch"];

private _unitW = _sw / TABLET_DESIGN_W;

// The recess: the hole's outer band, and the rows inside it.
private _recessW = TABLET_RECESS * _unitW;
private _recessH = TABLET_RECESS * (_sh / TABLET_DESIGN_H);
private _recess = [
    ["recessT", [_sx + _cw, _sy, _sw - 2 * _cw, _recessH]],
    ["recessB", [_sx + _cw, _sy + _sh - _recessH, _sw - 2 * _cw, _recessH]],
    ["recessL", [_sx, _sy + _ch, _recessW, _sh - 2 * _ch]],
    ["recessR", [_sx + _sw - _recessW, _sy + _ch, _recessW, _sh - 2 * _ch]],
    ["cornerTL", [_sx, _sy, _cw, _ch]],
    ["cornerTR", [_sx + _sw - _cw, _sy, _cw, _ch]],
    ["cornerBL", [_sx, _sy + _sh - _ch, _cw, _ch]],
    ["cornerBR", [_sx + _sw - _cw, _sy + _sh - _ch, _cw, _ch]]
];
_sx = _sx + _recessW;
_sy = _sy + _recessH;
_sw = _sw - 2 * _recessW;
_sh = _sh - 2 * _recessH;
_unitW = _sw / TABLET_DESIGN_W;
private _unitH = _sh / TABLET_DESIGN_H;

private _barH = TABLET_ROW_BAR * _unitH;
private _notifyH = TABLET_ROW_NOTIFY * _unitH;
// A row high per radio with TFAR or ACRE (FUNC(radioRowsDraw)).
private _netsH = TABLET_ROW_NETS * _unitH * ((count ([] call FUNC(netChannels))) max 1);
private _notifyY = _sy + _barH;
// The live tiles under the notification line, while they are on.
private _tilesOn = !isNil QEFUNC(tacpad_apps,panelTiles) && {missionNamespace getVariable [QEGVAR(tacpad_apps,show_tiles), false]};
// Or down the map's left edge, with Live tiles at = Side (user, 2026-12-24).
private _tilesSide = _tilesOn && {(missionNamespace getVariable [QEGVAR(tacpad_apps,tilePlace), "top"]) isEqualTo "side"};
private _tilesH = [0, TABLET_ROW_TILES * _unitH] select (_tilesOn && !_tilesSide);
private _tilesY = _notifyY + _notifyH;
private _mapY = _tilesY + _tilesH;
private _netsY = _sy + _sh - _netsH;
private _mapX = _sx;
private _mapW = _sw;
private _mapH = _netsY - _mapY;
// The key labels' strip, on the key edge; the map gives it the room, and has it
// back with the labels off.
private _stripK = [0, 1] select GVAR(hintsBasic);
private _hints = [];
if (_stripEdge isEqualTo "bottom") then {
    // The labels sit above the net row, which keeps the screen's foot (user,
    // 2026-12-24: "the hints on the flight tablet need to be above, not below.
    // Below they go into the frame and you can't read them").
    private _stripH = MAP_FIRST_STRIP_BOTTOM_U * _unitH * _stripK;
    _mapH = _mapH - _stripH;
    _hints = [_sx, _mapY + _mapH, _sw, _stripH];
} else {
    // The strip runs from under the top bar, beside the notification line and
    // the live tiles, so each label sits level with its key: started under the
    // tiles it pinned the top labels to its top and F1's covered F2 (user,
    // 2026-12-24: "the live tiles are overlapping with the icons on the right.
    // The icon for F1 is pushed down to cover up F2").
    // Icons only (the Key labels setting), the strip is an icon wide (user,
    // 2026-12-24 screenshot: "too wide").
    private _stripU = [MAP_FIRST_STRIP_U, MAP_FIRST_STRIP_ICON_U] select (GVAR(keyLabels) isEqualTo KEY_STYLE_ICON);
    private _stripW = _stripU * _unitW * _stripK;
    _mapW = _mapW - _stripW;
    _hints = [_mapX + _mapW, _notifyY, _stripW, _mapY + _mapH - _notifyY];
};
// The notification line and the live tiles stop at the key labels' strip.
private _topW = [_sw, _mapW] select (_stripEdge isNotEqualTo "bottom");
// The side column takes the map's left edge, under the top lines, down to the
// nets row; the key labels' strip keeps its place.
private _tiles = [_sx, _tilesY, _topW, _tilesH];
if (_tilesSide) then {
    private _colW = TABLET_COL_TILES * _unitW;
    _tiles = [_mapX, _mapY, _colW, _mapH];
    _mapX = _mapX + _colW;
    _mapW = _mapW - _colW;
};
private _cursorH = TABLET_ROW_CURSOR * _unitH;

createHashMapFromArray (_recess + [
    ["bar", [_sx, _sy, _sw, _barH]],
    ["notify", [_sx, _notifyY, _topW, _notifyH]],
    ["tiles", _tiles],
    ["map", [_mapX, _mapY, _mapW, _mapH]],
    ["cursor", [_mapX, _mapY + _mapH - _cursorH, _mapW, _cursorH]],
    ["hints", _hints],
    ["nets", [_sx, _netsY, _sw, _netsH]],
    ["gapX", TABLET_GAP * _unitW],
    ["gapY", TABLET_GAP * _unitH]
])
