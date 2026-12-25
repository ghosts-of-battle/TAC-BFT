#include "script_component.hpp"
/*
 * Author: YonV
 * Builds the helipad rows (DESIGN_VIEWS.md section 7): every helipad object,
 * invisible ones too when the setting says so, labelled by the nearest named
 * place and a number ("MOLOS H3"). Pads within the cluster distance also get
 * one cluster row with a count, drawn only zoomed out; their own rows are
 * drawn only zoomed in. Read once, at start.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_bft_fnc_scanHelipads
 *
 * Public: No
 */

private _centre = [worldSize * HALF, worldSize * HALF, 0];
private _pads = nearestObjects [_centre, [HELIPAD_CLASS], worldSize, true];
if (!GVAR(helipadsInvisible)) then {
    _pads = _pads select {private _pad = _x; (HELIPAD_INVISIBLE findIf {_pad isKindOf _x}) < 0};
};

// Numbered per place.
private _perPlace = createHashMap;
private _rows = [];
{
    private _pos = getPosATL _x;
    private _place = toUpper ([_pos] call FUNC(placeName));
    private _n = (_perPlace getOrDefault [_place, 0]) + 1;
    _perPlace set [_place, _n];
    private _label = trim format ["%1 H%2", _place, _n];
    _rows pushBack [format ["hp%1", hashValue _x], KIND_HELIPAD, _label, _pos, getDir _x, 0, true, KIND_HELIPAD, _x, 0, SOURCE_TERRAIN,
        false, 1, 0, 0, "", (getPosASL _x) select 2, [ZOOM_ANY]];
} forEach _pads;

// Clusters: greedy, nearest first from each unclaimed pad.
private _size = GVAR(helipadClusterSize);
private _claimed = [];
private _clusters = [];
if (_size > 0) then {
    {
        if (_forEachIndex in _claimed) then {continue};
        private _seed = _x select TRACK_POS;
        private _members = [];
        {
            if (!(_forEachIndex in _claimed) && {(_x select TRACK_POS) distance2D _seed <= _size}) then {_members pushBack _forEachIndex};
        } forEach _rows;
        if (count _members < 2) then {continue};
        _claimed append _members;
        private _sum = [0, 0, 0];
        {
            private _member = _rows select _x;
            _sum = _sum vectorAdd (_member select TRACK_POS);
            (_member select TRACK_EXTRA) set [0, ZOOM_IN];
        } forEach _members;
        private _pos = _sum vectorMultiply (1 / count _members);
        _clusters pushBack [format ["hpc%1", _forEachIndex], KIND_HELIPAD, format ["%1 x%2", _x select TRACK_CALLSIGN, count _members], _pos, 0, 0, true, KIND_HELIPAD, objNull, 0, SOURCE_TERRAIN,
            false, count _members, 0, 0, "", getTerrainHeightASL _pos, [ZOOM_OUT]];
    } forEach _rows;
};

GVAR(helipads) = _rows + _clusters;
