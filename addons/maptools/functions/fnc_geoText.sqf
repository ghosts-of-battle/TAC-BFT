#include "script_component.hpp"
/*
 * Author: YonV
 * READ GRID's second readout (user, 2026-12-24: lat-long or MGRS), from the
 * terrain's own geo point (CfgWorlds latitude and longitude; Arma stores the
 * latitude negated, north negative) taken as the map's south-west corner.
 *
 *   LAT/LONG  degrees, decimal - flat from the corner, metres per degree
 *             (a terrain is tens of km; the error is metres)
 *   MGRS      zone and band, the 100 km square's letters, five and five
 *             digits - the corner's UTM (BIS_fnc_posDegToUTM) plus the
 *             metres in
 *
 * "" for a terrain with no geo point (latitude and longitude both 0), or
 * with the setting off. Worked out once a terrain (GVAR(geo)).
 *
 * Not checked in game: that every terrain's geo point is its south-west
 * corner, and BIS_fnc_posDegToUTM south of the equator.
 *
 * Arguments:
 * 0: World position <ARRAY>
 *
 * Return Value:
 * The readout, "" for none <STRING>
 *
 * Example:
 * [getPosASL player] call tacbft_maptools_fnc_geoText
 *
 * Public: No
 */

params [["_pos", [], [[]]]];

private _kind = GVAR(gridSecond);
if (_kind isEqualTo GEO_NONE || {count _pos < 2}) exitWith {""};

if (GVAR(geo) isEqualTo []) then {
    private _world = configFile >> "CfgWorlds" >> worldName;
    private _lat = -(getNumber (_world >> "latitude"));
    private _lon = getNumber (_world >> "longitude");
    GVAR(geo) = if (_lat isEqualTo 0 && _lon isEqualTo 0) then {[false]} else {
        ([_lon, _lat] call BIS_fnc_posDegToUTM) params ["_e", "_n"];
        private _zone = 1 + floor ((_lon + GEO_LON_SHIFT) / GEO_ZONE_DEG);
        if (_lat < 0 && _n < 0) then {_n = _n + GEO_FALSE_NORTHING};
        private _bandAt = (floor (_lat / GEO_BAND_DEG) + GEO_BAND_SHIFT) max 0 min (count GEO_BANDS - 1);
        [true, _lat, _lon, _e, _n, _zone, GEO_BANDS select [_bandAt, 1]]
    };
};
GVAR(geo) params ["_has", ["_lat0", 0], ["_lon0", 0], ["_e0", 0], ["_n0", 0], ["_zone", 0], ["_band", ""]];
if (!_has) exitWith {""};

private _px = _pos select 0;
private _py = _pos select 1;

if (_kind isEqualTo GEO_LATLONG) exitWith {
    private _lat = _lat0 + _py / GEO_M_PER_DEG;
    private _lon = _lon0 + _px / (GEO_M_PER_DEG * cos _lat0);
    format ["%1%2 %3%4",
        (abs _lat) toFixed GEO_DEG_DECIMALS, ["S", "N"] select (_lat >= 0),
        (abs _lon) toFixed GEO_DEG_DECIMALS, ["W", "E"] select (_lon >= 0)
    ]
};

// MGRS: the 100 km square's column letter by the zone's set, its row letter
// offset on even zones.
private _e = _e0 + _px;
private _n = _n0 + _py;
private _set = GEO_COL_SETS select ((_zone - 1) % 3);
private _col = _set select [((floor (_e / GEO_SQUARE)) - 1) max 0 min (count _set - 1), 1];
private _rowAt = ((floor (_n / GEO_SQUARE)) + ([0, GEO_ROW_EVEN_SHIFT] select ((_zone % 2) isEqualTo 0))) % (count GEO_ROWS);
private _row = GEO_ROWS select [_rowAt, 1];
private _fnc_five = {
    private _digits = str (floor (_this % GEO_SQUARE));
    while {count _digits < GEO_DIGITS} do {_digits = "0" + _digits};
    _digits
};
format ["%1%2 %3%4 %5 %6", _zone, _band, _col, _row, _e call _fnc_five, _n call _fnc_five]
