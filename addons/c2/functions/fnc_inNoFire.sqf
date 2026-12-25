#include "script_component.hpp"
/*
 * Author: YonV
 * Whether a position lies inside one of a side's no-fire areas (design: a
 * support request from inside one is blocked - tacbft_support asks this): any
 * measure of that side whose type's trigger is nofire (CfgTacbftMeasures),
 * by tacbft_bft_fnc_shapeContains.
 *
 * Arguments:
 * 0: Position <ARRAY>
 * 1: Side <SIDE>
 *
 * Return Value:
 * The no-fire area's name, "" for none <STRING>
 *
 * Example:
 * [getPos player, west] call tacbft_c2_fnc_inNoFire
 *
 * Public: Yes
 */

params [["_pos", [0, 0, 0], [[]]], ["_side", sideUnknown, [sideUnknown]]];

private _pos2 = [_pos param [0, 0], _pos param [1, 0]];
private _list = [] call FUNC(measureList);
private _at = _list findIf {
    (_x get "side") isEqualTo _side
    && {((([_x get "type"] call EFUNC(bft,measureType)) getOrDefault ["trigger", ""]) isEqualTo TRIGGER_NOFIRE)}
    && {[_pos2, _x get "shape", _x get "points", _x get "size"] call EFUNC(bft,shapeContains)}
};
if (_at < 0) exitWith {""};
(_list # _at) get "name"
