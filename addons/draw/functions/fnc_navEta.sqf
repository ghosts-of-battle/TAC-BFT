#include "script_component.hpp"
/*
 * Author: YonV
 * The time to a NAV point at your own ground speed now, m:ss (user,
 * 2026-12-24: the ATAK manual's GO TO, "put that into our navigation
 * system"). Straight line, like the range beside it. "" when you are not
 * moving faster than NAV_ETA_MIN, or there is no point.
 *
 * Arguments:
 * 0: NAV point: unit or position <OBJECT, ARRAY>
 *
 * Return Value:
 * "ETA m:ss", or "" <STRING>
 *
 * Example:
 * [GVAR(navTo)] call tacbft_draw_fnc_navEta
 *
 * Public: No
 */

params [["_target", [], [objNull, []]]];

private _at = [_target] call FUNC(rbPos);
if (_at isEqualTo []) exitWith {""};

private _unit = call CBA_fnc_currentUnit;
private _v = velocity (vehicle _unit);
private _speed = vectorMagnitude [_v select 0, _v select 1, 0];
if (_speed < NAV_ETA_MIN) exitWith {""};

private _metres = (getPosASL _unit) distance2D _at;
format [NAV_ETA, [_metres / _speed, "MM:SS"] call BIS_fnc_secondsToString]
