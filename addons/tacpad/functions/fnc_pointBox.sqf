#include "script_component.hpp"
/*
 * Author: YonV
 * The box of what the mouse is on, while it moves over the map: the radial's
 * tapped-point box without the ring - what is there, its grid, height MSL,
 * range and bearing from me, and the provider's lines (user, 2026-12-24:
 * "whenever I move my mouse around, that window should be there"). On the
 * left, above the squad's names (FUNC(pointBoxAt)). Not while the radial is
 * open, which has its own; gone when the mouse leaves the map.
 *
 * Arguments:
 * 0: The map <CONTROL>
 * 1: The mouse, in screen coordinates [x, y]; [] takes the box away <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_map, [_mx, _my]] call tacbft_tacpad_fnc_pointBox
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]], ["_screen", [], [[]]]];

private _old = uiNamespace getVariable [QGVAR(pointBox), controlNull];
if (isNull _map || {_screen isEqualTo []} || {[] call FUNC(radialBusy)}) exitWith {
    ctrlDelete _old;
    uiNamespace setVariable [QGVAR(pointBox), controlNull];
};
// At most every POINT_BOX_S, and only when the mouse moved.
(_map getVariable [QGVAR(pointBoxLast), [-1, []]]) params ["_when", "_where"];
if (!isNull _old && {diag_tickTime - _when < POINT_BOX_S || _where isEqualTo _screen}) exitWith {};
_map setVariable [QGVAR(pointBoxLast), [diag_tickTime, _screen]];

private _context = [_map, _screen] call FUNC(radialContext);
private _display = ctrlParent _map;
(ctrlPosition _map) params ["_mx", "_my", "_mw", "_mh"];
private _parent = ctrlParentControlsGroup _map;
while {!isNull _parent} do {
    (ctrlPosition _parent) params ["_gx", "_gy"];
    _mx = _mx + _gx;
    _my = _my + _gy;
    _parent = ctrlParentControlsGroup _parent;
};

private _at = _context getOrDefault ["at", []];
if (_at isEqualTo [] || {_at isEqualTo objNull}) then {_at = _context getOrDefault ["pos", [0, 0]]};
private _atPos = if (_at isEqualType objNull) then {getPosASL _at} else {[_at # 0, _at # 1, getTerrainHeightASL [_at # 0, _at # 1]]};
private _from = getPosASL (call CBA_fnc_currentUnit);
private _bearing = round (_from getDir _atPos) mod 360;
private _isPoint = (_context getOrDefault ["kind", RADIAL_KIND_POINT]) isEqualTo RADIAL_KIND_POINT;
private _rows = [
    format [RADIAL_GRID_FORMAT, mapGridPosition _atPos],
    format [RADIAL_MSL_FORMAT, round (_atPos # 2)],
    format [RADIAL_RB_FORMAT, round (_from distance2D _atPos), [_bearing, RADIAL_BEARING_DIGITS] call CBA_fnc_formatNumber, RADIAL_DEG]
];
{
    if (_x isEqualType "" && {(_x select [0, count RADIAL_LINE_GRID]) isNotEqualTo RADIAL_LINE_GRID}) then {_rows pushBack _x};
} forEach (_context getOrDefault ["lines", []]);
private _title = [toUpper (_context getOrDefault ["title", ""]), RADIAL_POINT_NAME] select _isPoint;

private _scale = GVAR(uiScale);
private _gapX = RADIAL_GAP_PX * pixelW * _scale;
private _gapY = RADIAL_GAP_PX * pixelH * _scale;
private _padX = _gapX / 2;
private _padY = _gapY / 2;
private _textNeed = [_title, true] call FUNC(radialTextW);
{_textNeed = _textNeed max ([_x, false, FONT_MONO] call FUNC(radialTextW))} forEach _rows;
private _boxW = (_textNeed + 2 * _padX) min (_mw - 2 * _gapX);
private _rowH = [RADIAL_TEXT] call FUNC(textH);
private _boxH = _rowH * (count _rows + 1) + _padY * 2;
([_map, [_mx, _my, _mw, _mh], _boxW, _boxH, [_gapX, _gapY]] call FUNC(pointBoxAt)) params ["_bx", "_by"];
// Never under the mouse, or the map would lose it to the box: up to the
// map's top while the mouse is on that corner.
_screen params ["_sx", "_sy"];
if (_sx > _mx + _bx - _gapX && {_sx < _mx + _bx + _boxW + _gapX} && {_sy > _my + _by - _gapY}) then {
    _by = _gapY;
    private _paneAt = [RADIAL_BOX_PANE] call (uiNamespace getVariable [QGVAR(paneHandler), {[]}]);
    if (!isNil "_paneAt" && {_paneAt isEqualType []} && {count _paneAt isEqualTo 4}) then {
        _by = ((_paneAt # 1) - _my) max _gapY;
    };
};

ctrlDelete _old;
// Its own group the box's size, so the map round it still takes the mouse.
private _group = _display ctrlCreate [QGVAR(panel), -1];
_group ctrlSetPosition [_mx + _bx, _my + _by, _boxW, _boxH];
_group ctrlCommit 0;
_group ctrlEnable false;
uiNamespace setVariable [QGVAR(pointBox), _group];
[_group, [0, 0, _boxW, _boxH], RADIAL_BOX_COLOUR] call FUNC(drawFill);
private _textW = _boxW - 2 * _padX;
private _rowY = _padY;
[_group, [_padX, _rowY, _textW, _rowH], _title, RADIAL_BOX_INK, RADIAL_TEXT, true, "left", false, "", false] call FUNC(drawText);
{
    _rowY = _rowY + _rowH;
    [_group, [_padX, _rowY, _textW, _rowH], _x, RADIAL_BOX_DIM, RADIAL_TEXT, false, "left", false, FONT_MONO, false] call FUNC(drawText);
} forEach _rows;
