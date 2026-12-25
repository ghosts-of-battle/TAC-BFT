#include "script_component.hpp"
/*
 * Author: YonV
 * Server: where a man or vehicle goes for GO TO, BRING, a map send and
 * UNSTUCK, as a position ASL.
 *
 * - A spot with a height (a man's or vehicle's own place, ATL) keeps it: a
 *   deck, a floor of a building, the sea's surface.
 * - A spot without one (a map click): the ground on land; over water the
 *   highest surface there (a carrier's deck), else the sea's surface - not
 *   the sea floor.
 * - On land at ground level, a free place near it when there is one.
 *
 * Arguments:
 * 0: The spot, [x, y] or [x, y, z ATL] <ARRAY>
 * 1: What goes there <OBJECT>
 *
 * Return Value:
 * Position ASL <ARRAY>
 *
 * Example:
 * [_pos, _veh] call tacbft_app_adminpanel_fnc_safePos
 *
 * Public: No
 */

params [["_pos", [0, 0, 0], [[]]], ["_what", objNull, [objNull]]];

private _ground = [_pos # 0, _pos # 1];
private _floor = getTerrainHeightASL _ground;
private _water = surfaceIsWater _ground;
private _asl = switch (true) do {
    case (count _pos > 2): {ATLToASL [_pos # 0, _pos # 1, _pos # 2]};
    case (_water): {
        private _hits = lineIntersectsSurfaces [[_pos # 0, _pos # 1, SURFACE_PROBE_ASL], [_pos # 0, _pos # 1, _floor], _what, objNull, true, 1, "GEOM", "NONE"];
        private _top = if (_hits isEqualTo []) then {SEA_LEVEL} else {((_hits # 0) # 0) # 2};
        [_pos # 0, _pos # 1, _top max _floor]
    };
    default {[_pos # 0, _pos # 1, _floor]};
};

if (_water || {(_asl # 2) - _floor > GROUND_ABOVE_M}) exitWith {_asl};
private _free = [_pos # 0, _pos # 1, 0] findEmptyPosition [0, SAFE_RADIUS, typeOf _what];
if (_free isEqualTo []) exitWith {_asl};
[_free # 0, _free # 1, getTerrainHeightASL [_free # 0, _free # 1]]
