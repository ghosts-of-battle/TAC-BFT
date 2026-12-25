#include "script_component.hpp"
/*
 * Author: YonV
 * A place said short: the landing site drawn there, or its grid.
 *
 * Arguments:
 * 0: Position <ARRAY>
 *
 * Return Value:
 * Text, e.g. "LZ EAGLE" or "GRID 028050" <STRING>
 *
 * Example:
 * [getPosATL _vehicle] call tacbft_flight_fnc_place
 *
 * Public: Yes
 */

params [["_pos", [0, 0, 0], [[]]]];

private _side = side group player;
private _best = createHashMap;
private _near = PLACE_NEAR_M;
{
    if ((_x get "side") isNotEqualTo _side || {!((_x get "type") in PLACE_MEASURES)}) then {continue};
    private _away = [[_pos # 0, _pos # 1], _x get "shape", _x get "points", _x get "size"] call EFUNC(bft,shapeDistance);
    if (_away < 0 || _away > _near) then {continue};
    _near = _away;
    _best = _x;
} forEach ([] call EFUNC(c2,measureList));

if (count _best isEqualTo 0) exitWith {format ["GRID %1", mapGridPosition _pos]};
[_best] call EFUNC(c2,measureLabel)
