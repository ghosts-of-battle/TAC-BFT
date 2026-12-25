#include "script_component.hpp"
/*
 * Author: YonV
 * Builds the runway rows (DESIGN_VIEWS.md section 6) from the terrain's
 * airports and placed dynamic airports (a carrier). The terrain's are read
 * once; dynamic ones on every call (FUNC(scanTerrain) runs it on a slow timer).
 *
 * Per airport: ilsPosition is the touchdown point and ilsDirection points out
 * along the approach, so landing is the opposite way (not checked on every
 * terrain). Length is the spread of the taxi points along the runway; with no
 * points it is RUNWAY_LENGTH_DEFAULT.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_bft_fnc_scanAirfields
 *
 * Public: No
 */

private _fnc_runway = {
    params ["_id", "_touch", "_dir", "_taxi", "_name"];
    private _heading = (((-(_dir select 0)) atan2 (-(_dir param [2, 0]))) + FULL_TURN) % FULL_TURN;
    private _axis = [sin _heading, cos _heading, 0];
    private _from = 0;
    private _to = 0;
    for "_i" from 0 to (count _taxi - 2) step 2 do {
        private _along = ([_taxi select _i, _taxi select (_i + 1), 0] vectorDiff _touch) vectorDotProduct _axis;
        _from = _from min _along;
        _to = _to max _along;
    };
    private _length = _to - _from;
    if (_taxi isEqualTo []) then {_length = RUNWAY_LENGTH_DEFAULT};
    _length = _length max RUNWAY_LENGTH_MIN;
    private _centre = _touch vectorAdd (_axis vectorMultiply (_from + _length * HALF));
    private _numbers = [_heading] call FUNC(runwayNumbers);
    if (_name isEqualTo "") then {_name = [_centre] call FUNC(placeName)};
    [_id, KIND_RUNWAY, _name, _centre, _heading, 0, true, KIND_RUNWAY, objNull, 0, SOURCE_TERRAIN,
        false, 1, 0, 0, "", getTerrainHeightASL _centre, [_length, _numbers, _touch]]
};

if (isNil QGVAR(runwaysStatic)) then {
    GVAR(runwaysStatic) = [];
    private _world = configFile >> "CfgWorlds" >> worldName;
    private _secondary = "true" configClasses (_world >> "SecondaryAirports");
    {
        private _cfg = [_secondary param [_x - 1, configNull], _world] select (_x isEqualTo 0);
        if (isNull _cfg) then {continue};
        private _pos = getArray (_cfg >> "ilsPosition");
        private _dir = getArray (_cfg >> "ilsDirection");
        if (count _pos < 2 || count _dir < 3) then {continue};
        GVAR(runwaysStatic) pushBack ([
            format ["rw%1", _x],
            [_pos select 0, _pos select 1, 0],
            _dir,
            getArray (_cfg >> "ilsTaxiOff") + getArray (_cfg >> "ilsTaxiIn"),
            ""
        ] call _fnc_runway);
    } forEach (allAirports select 0);
};

private _dynamic = [];
{
    private _object = _x;
    private _cfg = configOf _object;
    private _local = getArray (_cfg >> "ilsPosition");
    private _dirLocal = getArray (_cfg >> "ilsDirection");
    if (count _local < 2 || count _dirLocal < 3) then {continue};
    private _touch = _object modelToWorld [_local select 0, _local select 1, 0];
    _touch set [2, 0];
    // The direction turns with the object (not checked on every carrier).
    private _dir = _object vectorModelToWorld [_dirLocal select 0, _dirLocal select 2, 0];
    private _taxi = [];
    private _points = getArray (_cfg >> "ilsTaxiOff");
    for "_i" from 0 to (count _points - 2) step 2 do {
        private _p = _object modelToWorld [_points select _i, _points select (_i + 1), 0];
        _taxi append [_p select 0, _p select 1];
    };
    _dynamic pushBack ([
        format ["rwd%1", hashValue _object],
        _touch,
        [_dir select 0, 0, _dir select 1],
        _taxi,
        getText (_cfg >> "displayName")
    ] call _fnc_runway);
} forEach ((allAirports select 1) select {!isNull _x});

GVAR(runways) = GVAR(runwaysStatic) + _dynamic;
