#include "script_component.hpp"
/*
 * Author: YonV
 * ROAD ROUTE on one map: each leg along the road the path finder gave
 * (FUNC(roadAdd)), with the metres along it at the leg's end; a leg still
 * waiting, or with no road, is a straight line with its straight distance
 * ("NO ROAD" on the second). The total along the legs at the last point and,
 * while ROAD ROUTE is running, the straight band to the cursor.
 *
 * Arguments:
 * 0: Map control <CONTROL>
 * 1: Ink colour <ARRAY>
 * 2: Accent colour <ARRAY>
 * 3: Label size <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_map, _ink, _accent, 0.045] call tacbft_maptools_fnc_drawRoad
 *
 * Public: No
 */

params ["_map", "_ink", "_accent", "_size"];

private _points = GVAR(road);
if (_points isEqualTo []) exitWith {};

private _total = 0;
{
    _x params ["_state", "_path", "_metres"];
    private _from = _points select _forEachIndex;
    private _to = _points select (_forEachIndex + 1);
    if (_state isEqualTo ROAD_DONE) then {
        for "_i" from 1 to (count _path - 1) do {
            _map drawLine [_path select (_i - 1), _path select _i, _accent];
        };
        _total = _total + _metres;
        [_map, _to, "  " + ([_metres] call FUNC(distanceText)), _accent, _size] call FUNC(label);
    } else {
        _map drawLine [_from, _to, _ink];
        private _straight = _from distance2D _to;
        _total = _total + _straight;
        private _text = [_straight] call FUNC(distanceText);
        if (_state isEqualTo ROAD_NONE) then {_text = _text + ROAD_NONE_TEXT};
        [_map, _to, "  " + _text, _ink, _size] call FUNC(label);
    };
} forEach GVAR(roadLegs);

{
    _map drawIcon [GVAR(dotIcon), _accent, _x, ICON_SIZE_DOT, ICON_SIZE_DOT, 0];
} forEach _points;

if (count _points > 1) then {
    private _screen = _map ctrlMapWorldToScreen (_points select -1);
    private _under = _map ctrlMapScreenToWorld [_screen select 0, (_screen select 1) + _size * OWN_LINE_K];
    [_map, _under, format ["  TOTAL %1", [_total] call FUNC(distanceText)], _accent, _size] call FUNC(label);
};

if (GVAR(tool) isEqualTo TOOL_ROAD && {GVAR(cursor) isNotEqualTo []}) then {
    _map drawLine [_points select -1, GVAR(cursor), _ink];
};
