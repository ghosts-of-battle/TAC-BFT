#include "script_component.hpp"
/*
 * Author: YonV
 * The squad's live POINT HERE pointers on a map (FUNC(pointShow)): a ring that
 * pulses about the point, a dot at it, and who pointed. Gone after
 * POINT_SHOW_S.
 *
 * Arguments:
 * 0: The map <CONTROL>
 * 1: Metres per pixel on it <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_map, _mpp] call tacbft_draw_fnc_pointDraw
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]], ["_mpp", 1, [0]]];

if (GVAR(points) isEqualTo []) exitWith {};
GVAR(points) = GVAR(points) select {(_x select 2) > time};

private _colour = ["accent"] call EFUNC(tacpad,theme);
private _pulse = (time % POINT_PULSE_S) / POINT_PULSE_S;
{
    _x params ["_pos", "_name"];
    private _r = (POINT_RING_PX * (1 + _pulse)) * _mpp;
    _map drawEllipse [_pos, _r, _r, 0, _colour, ""];
    _map drawIcon [DOT_ICON, _colour, _pos, POINT_DOT_PX, POINT_DOT_PX, 0, "  " + _name, 2, RB_TEXT_SIZE, RB_FONT, "right"];
} forEach GVAR(points);
