#include "script_component.hpp"
/*
 * Author: YonV
 * What an empty board cell shows: the distance from a position (the squad
 * leader's) to the column's measure or map marker, "850 M" or "1.1 KM".
 *
 * Arguments:
 * 0: Position [x, y] or [x, y, z] <ARRAY>
 * 1: Column key: a measure id or "mk:<marker>" <STRING>
 *
 * Return Value:
 * Text, "" for no column or no such measure <STRING>
 *
 * Example:
 * [getPosATL leader _group, "M12"] call tacbft_c2_fnc_columnDistance
 *
 * Public: No
 */

params [["_pos", [], [[]]], ["_key", "", [""]]];

if (count _pos < 2 || _key isEqualTo "") exitWith {""};
private _metres = -1;
if ((_key select [0, count MARKER_KEY]) isEqualTo MARKER_KEY) then {
    private _marker = [_key select [count MARKER_KEY]] call FUNC(markerGet);
    if (_marker isNotEqualTo []) then {
        _metres = (_marker # 1) distance2D [_pos # 0, _pos # 1];
    };
} else {
    private _measure = [_key] call FUNC(measureGet);
    if (count _measure > 0) then {
        _metres = [[_pos # 0, _pos # 1], _measure get "shape", _measure get "points", _measure getOrDefault ["size", 0]] call EFUNC(bft,shapeDistance);
    };
};
if (_metres < 0) exitWith {""};
if (_metres < KM_FROM) exitWith {format ["%1 M", round _metres]};
format ["%1 KM", (round (_metres / KM_FROM * 10)) / 10]
