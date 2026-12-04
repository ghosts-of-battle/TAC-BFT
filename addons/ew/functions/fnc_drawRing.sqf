#include "script_component.hpp"
/*
 * Author: YonV
 * A ring - or an arc of one - drawn as dots, the suite drawing with fills and
 * nothing else (the DRONES > ENEMY scope's rings). North up, clockwise, round
 * on screen: the radius is given in y units and the x radius follows it
 * through the pixel scales. A clip circle drops every dot outside it, so a
 * mast's coverage stays inside the RADAR scope.
 *
 * Arguments:
 * 0: Parent <CONTROL>
 * 1: Centre [x, y] <ARRAY>
 * 2: Radius, y units <NUMBER>
 * 3: RGBA <ARRAY>
 * 4: Dots <NUMBER> (optional, default RING_DOTS)
 * 5: Dot size, px <NUMBER> (optional, default RING_DOT_PX)
 * 6: Arc [from, to], degrees from north <ARRAY> (optional, default the whole ring)
 * 7: Clip circle [x, y, radius in y units], [] for none <ARRAY> (optional, default [])
 *
 * Return Value:
 * None
 *
 * Example:
 * [_body, [_cx, _cy], _ry, _muted, 48, 2] call tacbft_ew_fnc_drawRing
 *
 * Public: No
 */

params [
    ["_parent", controlNull, [controlNull]],
    ["_centre", [0, 0], [[]], 2],
    ["_ry", 0, [0]],
    ["_colour", [0, 0, 0, 0], [[]]],
    ["_dots", RING_DOTS, [0]],
    ["_dotPx", RING_DOT_PX, [0]],
    ["_arc", [0, DEGREES_FULL], [[]], 2],
    ["_clip", [], [[]]]
];

if (isNull _parent || _ry <= 0 || _dots < 1) exitWith {};

_centre params ["_cx", "_cy"];
_arc params ["_from", "_to"];
_clip params [["_kx", 0], ["_ky", 0], ["_kr", -1]];

private _rx = _ry * pixelW / pixelH;
private _krx = _kr * pixelW / pixelH;
private _dw = _dotPx * pixelW;
private _dh = _dotPx * pixelH;
// A whole ring spaces its dots round the circle; an arc puts one on each end.
private _steps = [(_dots - 1) max 1, _dots] select ((_to - _from) >= DEGREES_FULL);

for "_i" from 0 to (_dots - 1) do {
    private _a = _from + (_to - _from) * _i / _steps;
    private _px = _cx + (sin _a) * _rx;
    private _py = _cy - (cos _a) * _ry;
    if (_kr > 0 && {(((_px - _kx) / _krx) ^ 2 + ((_py - _ky) / _kr) ^ 2) > 1}) then {continue};
    [_parent, [_px - _dw / 2, _py - _dh / 2, _dw, _dh], _colour] call EFUNC(tacpad,drawFill);
};
