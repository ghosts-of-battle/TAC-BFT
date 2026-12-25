#include "script_component.hpp"
/*
 * Author: YonV
 * A missile was fired at the aircraft this player crews (XEH_postInit): kept for
 * the page, said once in a notice with the way it comes from.
 *
 * Arguments:
 * 0: The aircraft <OBJECT>
 * 1: Ammo class <STRING>
 * 2: Where it was fired from, ASL <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_vehicle, "M_Titan_AA", getPosASL _launcher] call tacbft_app_threat_fnc_launched
 *
 * Public: No
 */

params [["_vehicle", objNull, [objNull]], ["_ammo", "", [""]], ["_from", [], [[]]]];
if (isNull _vehicle || {_vehicle isNotEqualTo ([] call EFUNC(flight,aircraft))} || {count _from < 2}) exitWith {};

private _now = CBA_missionTime;
private _bearing = _vehicle getDir _from;
GVAR(launches) = GVAR(launches) select {_now - (_x # 4) < LAUNCH_KEEP};
private _same = GVAR(launches) findIf {
    private _turn = abs (((_x # 1) - _bearing + HALF_TURN + DEG_FULL) mod DEG_FULL - HALF_TURN);
    _now - (_x # 4) < LAUNCH_SAME && _turn < LAUNCH_SAME_DEG
};
if (_same >= 0) exitWith {};

// The magazine has the name a player knows; an ammo class has none.
private _what = getText (configFile >> "CfgAmmo" >> _ammo >> "displayName");
if (_what isEqualTo "") then {_what = "MISSILE"};
GVAR(launches) pushBack [format ["launch:%1", _now], _bearing, toUpper _what, getPosASL _vehicle, _now, dayTime];
["THREAT", format ["LAUNCH %1", [_bearing] call FUNC(bearing)], FLIGHT_RED] call EFUNC(notify,notify);
