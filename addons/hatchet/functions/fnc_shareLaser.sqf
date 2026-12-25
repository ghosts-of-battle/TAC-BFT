#include "script_component.hpp"
/*
 * Author: YonV
 * Shares where the aircraft's laser points, for everybody's map (FUNC(lasers)). One
 * of the crew does it, and only when the spot has moved or gone.
 *
 * Arguments:
 * 0: The aircraft <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_vehicle] call tacbft_hatchet_fnc_shareLaser
 *
 * Public: No
 */

params [["_vehicle", objNull, [objNull]]];
if (isNull _vehicle || {([_vehicle] call EFUNC(flight,crewLead)) isNotEqualTo player}) exitWith {};

private _target = laserTarget _vehicle;
private _was = (_vehicle getVariable [QGVAR(laser), []]) param [0, []];
if (isNull _target) exitWith {
    if (_was isNotEqualTo []) then {_vehicle setVariable [QGVAR(laser), [], true]};
};
private _pos = getPosATL _target;
if (_was isNotEqualTo [] && {_was distance2D _pos < LASER_MOVED}) exitWith {};
_vehicle setVariable [QGVAR(laser), [_pos, side group player], true];
