#include "script_component.hpp"
/*
 * Author: YonV
 * ROAD ROUTE: a press adds a point. From the second point on, the leg from
 * the point before is asked of the game's own path finder (calculatePath, a
 * car on the roads); the answer comes a few frames later and the leg's
 * straight line becomes the road (user, 2026-12-24: routes that follow
 * roads).
 *
 * A leg is [state, path, metres]:
 *   ROAD_WAIT  asked, no answer yet - drawn straight
 *   ROAD_DONE  the road's points, and the metres along them
 *   ROAD_NONE  the finder gave nothing - drawn straight, "NO ROAD"
 *
 * An answer for a route that has since been cleared or restarted is dropped:
 * each route has its own number (GVAR(roadGen)).
 *
 * Not checked in game: calculatePath's answer (PathCalculated) on every
 * terrain, and that it comes once.
 *
 * Arguments:
 * 0: The point, world position <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_pos] call tacbft_maptools_fnc_roadAdd
 *
 * Public: No
 */

params [["_pos", [], [[]]]];

if (count _pos < 2) exitWith {};

GVAR(road) pushBack _pos;
private _count = count GVAR(road);
if (_count < 2) exitWith {};

private _from = GVAR(road) select (_count - 2);
private _index = GVAR(roadLegs) pushBack [ROAD_WAIT, [], 0];

private _agent = calculatePath [ROAD_VEHICLE, ROAD_BEHAVIOUR, _from, _pos];
if (isNull _agent) exitWith {
    GVAR(roadLegs) set [_index, [ROAD_NONE, [], 0]];
};

_agent setVariable [QGVAR(roadLeg), [GVAR(roadGen), _index]];
_agent addEventHandler ["PathCalculated", {
    params ["_agent", "_path"];
    (_agent getVariable [QGVAR(roadLeg), [-1, -1]]) params ["_gen", "_index"];
    deleteVehicle _agent;

    if (_gen isNotEqualTo GVAR(roadGen)) exitWith {};
    private _leg = GVAR(roadLegs) param [_index, []];
    if (_leg isEqualTo [] || {(_leg select 0) isNotEqualTo ROAD_WAIT}) exitWith {};

    if (count _path < 2) exitWith {
        GVAR(roadLegs) set [_index, [ROAD_NONE, [], 0]];
    };

    private _metres = 0;
    for "_i" from 1 to (count _path - 1) do {
        _metres = _metres + ((_path select (_i - 1)) distance2D (_path select _i));
    };
    GVAR(roadLegs) set [_index, [ROAD_DONE, _path, _metres]];
}];
