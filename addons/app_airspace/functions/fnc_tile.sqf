#include "script_component.hpp"
/*
 * Author: YonV
 * The AIRSPACE tile: CLEAR (inside none of the air controls drawn), or CONFLICT
 * and what with; NONE when no air control is drawn (user, 2026-12-24: "airspace
 * clear" made no sense with nothing drawn). None outside an aircraft.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Tile entries, one [appId, kicker, qualifier, value, detail, state, icon] <ARRAY>
 *
 * Example:
 * [] call tacbft_app_airspace_fnc_tile
 *
 * Public: No
 */

private _vehicle = [] call EFUNC(flight,aircraft);
if (isNull _vehicle) exitWith {[]};

private _first = ([_vehicle] call FUNC(rows)) param [0, []];
private _height = [SAY_ALT, (getPosATL _vehicle) # 2] call EFUNC(flight,say);
if (_first isEqualTo []) exitWith {[[AIRSPACE_APP, "AIRSPACE", _height, AIRSPACE_NONE_WORD, AIRSPACE_NONE_DETAIL, "rest", ""]]};
if (_first # ROW_CONFLICT) exitWith {[[AIRSPACE_APP, "AIRSPACE", _height, "CONFLICT", _first # ROW_LABEL, "alert", ""]]};
[[
    AIRSPACE_APP, "AIRSPACE", _height, "CLEAR",
    format ["%1  %2", _first # ROW_LABEL, ["INSIDE", [SAY_DIST, _first # ROW_DISTANCE] call EFUNC(flight,say)] select !(_first # ROW_INSIDE)],
    "ok", ""
]]
