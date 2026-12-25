#include "script_component.hpp"
/*
 * Author: YonV
 * The airspace measures against the aircraft: the side's that are its crew's squad's
 * or shared (tacbft_c2_fnc_owns), nearest first, a conflict before everything. A
 * CONFLICT is a measure that keeps aircraft out with this one inside it, in its
 * band; its advice is how to get clear.
 *
 * Arguments:
 * 0: Aircraft <OBJECT>
 *
 * Return Value:
 * Rows, columns as the ROW_* defines <ARRAY>
 *
 * Example:
 * private _rows = [_vehicle] call tacbft_app_airspace_fnc_rows
 *
 * Public: No
 */

params [["_vehicle", objNull, [objNull]]];
if (isNull _vehicle) exitWith {[]};

private _side = side group player;
private _squad = groupId group player;
private _pos = getPosATL _vehicle;
private _height = _pos # 2;
private _keyed = [];
private _rows = [];
{
    private _type = _x get "type";
    if (_type isEqualTo "" || {(_x get "side") isNotEqualTo _side}) then {continue};
    private _props = [_type] call EFUNC(bft,measureType);
    if (!((_props getOrDefault ["layer", ""]) in LAYERS_LISTED) || {!([_x, _squad] call EFUNC(c2,owns))}) then {continue};

    (_x getOrDefault ["alt", []]) params [["_floor", -1, [0]], ["_ceiling", -1, [0]]];
    private _inside = [_pos, _x get "shape", _x get "points", _x get "size"] call EFUNC(bft,shapeContains);
    private _keepOut = (_props getOrDefault ["trigger", ""]) isEqualTo TRIGGER_KEEP_OUT || {_type in TYPES_KEEP_OUT};
    private _conflict = _inside && _keepOut && {_ceiling < 0 || {_height >= _floor && _height <= _ceiling}};
    private _edge = [_pos, _x] call FUNC(edge);
    if (_edge isEqualTo []) then {continue};
    private _away = _pos distance2D _edge;

    private _advice = [];
    if (_conflict) then {
        if (_ceiling >= 0) then {_advice pushBack format ["CLIMB ABOVE %1", [SAY_ALT, _ceiling] call EFUNC(flight,say)]};
        if (_floor > 0) then {_advice pushBack format ["DESCEND BELOW %1", [SAY_ALT, _floor] call EFUNC(flight,say)]};
        _advice pushBack format ["LEAVE %1%2 %3",
            [round (_pos getDir _edge) mod DEG_FULL, DIGITS_BEARING] call CBA_fnc_formatNumber, toString [176],
            [SAY_DIST, _away] call EFUNC(flight,say)
        ];
    };

    // The label without its band, which has its own column.
    private _bare = +_x;
    _bare deleteAt "alt";
    _keyed pushBack [[1, 0] select _conflict, [_away, 0] select _inside, count _rows];
    _rows pushBack [
        _x get "id",
        [_bare] call EFUNC(c2,measureLabel),
        [_floor, _ceiling] call FUNC(band),
        _away,
        _inside,
        _keepOut,
        _conflict,
        _advice joinString ", OR ",
        _edge
    ];
} forEach ([] call EFUNC(c2,measureList));
_keyed sort true;
_keyed apply {_rows select (_x # 2)}
