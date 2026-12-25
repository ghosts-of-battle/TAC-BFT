#include "script_component.hpp"
/*
 * Author: YonV
 * The THREAT tile: a launch while it is new, else the nearest threat; red inside its
 * ring. None outside an aircraft.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Tile entries, one [appId, kicker, qualifier, value, detail, state, icon] <ARRAY>
 *
 * Example:
 * [] call tacbft_app_threat_fnc_tile
 *
 * Public: No
 */

private _vehicle = [] call EFUNC(flight,aircraft);
if (isNull _vehicle) exitWith {[]};

private _newest = GVAR(launches) param [count GVAR(launches) - 1, []];
if (_newest isNotEqualTo [] && {CBA_missionTime - (_newest # 4) < LAUNCH_HOT}) exitWith {
    [[THREAT_APP, "THREAT", KIND_LAUNCH, [_newest # 1] call FUNC(bearing), _newest # 2, "alert", ""]]
};

private _rows = ([_vehicle, true] call FUNC(contacts)) select {(_x # ROW_KIND) isNotEqualTo KIND_LAUNCH};
if (_rows isEqualTo []) exitWith {[[THREAT_APP, "THREAT", "", "NONE", "NOTHING REPORTED", "rest", ""]]};
private _first = _rows # 0;
[[
    THREAT_APP, "THREAT", format ["%1 NEAR", count _rows],
    [_first # ROW_BEARING] call FUNC(bearing),
    format ["%1  %2", _first # ROW_LABEL, [SAY_DIST, _first # ROW_DISTANCE] call EFUNC(flight,say)],
    ["warn", "alert"] select ((_first # ROW_DISTANCE) < (_first # ROW_RING)),
    ""
]]
