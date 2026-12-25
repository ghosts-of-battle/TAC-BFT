#include "script_component.hpp"
/*
 * Author: YonV
 * The LOS height profile (FUNC(profile)) as a strip on the map, under the
 * measured line: the ground in ink, the sight line from eye to target in the
 * accent when clear and in ink when blocked, a dot where it is blocked, and
 * the lowest and highest ground in metres. Laid out in screen units, so it
 * keeps its size as the map zooms; every corner is turned back into the
 * world for the map's draw commands.
 *
 * Arguments:
 * 0: Map control <CONTROL>
 * 1: Ground colour <ARRAY>
 * 2: Ink colour <ARRAY>
 * 3: Accent colour <ARRAY>
 * 4: Label size <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_map, _ground, _ink, _accent, 0.045] call tacbft_maptools_fnc_drawProfile
 *
 * Public: No
 */

params ["_map", "_groundColour", "_ink", "_accent", "_size"];

if (GVAR(los) isEqualTo [] || {GVAR(losProfile) isEqualTo []}) exitWith {};
GVAR(los) params ["_from", "_to", "_clear", "_where"];
GVAR(losProfile) params ["_heights", "_eye", "_target"];
if (count _heights < 2) exitWith {};

// The strip's box, in screen units: centred under the line's lower end.
private _k = _size / LABEL_SIZE;
private _w = PROFILE_W * _k;
private _h = PROFILE_H * _k;
private _sa = _map ctrlMapWorldToScreen _from;
private _sb = _map ctrlMapWorldToScreen _to;
private _left = (((_sa select 0) + (_sb select 0)) / 2) - (_w / 2);
private _top = ((_sa select 1) max (_sb select 1)) + _size * PROFILE_GAP_K;

private _low = selectMin (_heights + [_eye, _target]);
private _high = selectMax (_heights + [_eye, _target]);
private _span = (_high - _low) max PROFILE_SPAN_MIN;
private _last = count _heights - 1;

// Screen x, y for sample i at height z, turned into the world.
private _fnc_at = {
    params ["_i", "_z"];
    _map ctrlMapScreenToWorld [_left + _w * (_i / _last), _top + _h * (1 - ((_z - _low) / _span))]
};

private _corner = _map ctrlMapScreenToWorld [_left, _top];
private _far = _map ctrlMapScreenToWorld [_left + _w, _top + _h];
private _centre = [((_corner select 0) + (_far select 0)) / 2, ((_corner select 1) + (_far select 1)) / 2];
private _back = +_groundColour;
_back set [3, PROFILE_BACK_ALPHA];
_map drawRectangle [_centre, abs ((_far select 0) - (_corner select 0)) / 2, abs ((_far select 1) - (_corner select 1)) / 2, 0, _back, FILL_SOLID];

for "_i" from 1 to _last do {
    _map drawLine [[_i - 1, _heights select (_i - 1)] call _fnc_at, [_i, _heights select _i] call _fnc_at, _ink];
};

private _colour = [_ink, _accent] select _clear;
_map drawLine [[0, _eye] call _fnc_at, [_last, _target] call _fnc_at, _colour];

if (!_clear && {_where isNotEqualTo []}) then {
    private _len = _from distance2D _to;
    private _i = if (_len > 0) then {_last * ((_from distance2D _where) / _len)} else {0};
    _map drawIcon [GVAR(dotIcon), _accent, [_i, _where select 2] call _fnc_at, ICON_SIZE_DOT, ICON_SIZE_DOT, 0];
};

[_map, _corner, format [PROFILE_TEXT, round _low, round _high], _ink, _size] call FUNC(label);
