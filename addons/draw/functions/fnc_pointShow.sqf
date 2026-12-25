#include "script_component.hpp"
/*
 * Author: YonV
 * A squad member's POINT HERE, on the server's word (FUNC(srvPoint)): kept for
 * POINT_SHOW_S and drawn on every map this player has open (FUNC(pointDraw)).
 * A second pointer from the same man replaces his first.
 *
 * Arguments:
 * 0: Where, [x, y] <ARRAY>
 * 1: Who pointed <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * [[_x, _y], "Hale"] remoteExecCall ["tacbft_draw_fnc_pointShow", _squad]
 *
 * Public: No
 */

params [["_pos", [], [[]], [2]], ["_name", "", [""]]];

if (!hasInterface || {!([] call EFUNC(common,fromServer))}) exitWith {};

GVAR(points) = GVAR(points) select {(_x select 1) isNotEqualTo _name && {(_x select 2) > time}};
GVAR(points) pushBack [_pos, _name, time + POINT_SHOW_S];
