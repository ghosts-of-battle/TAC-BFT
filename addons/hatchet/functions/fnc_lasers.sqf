#include "script_component.hpp"
/*
 * Author: YonV
 * The laser spots of the side's H-60s as map marks (tacbft_bft_fnc_registerLayer):
 * one per aircraft while it lases, gone when it stops or its crew gets out.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Rows [position, marker class, label, colour] <ARRAY>
 *
 * Example:
 * [] call tacbft_hatchet_fnc_lasers
 *
 * Public: No
 */

if (!GVAR(on)) exitWith {[]};
private _side = side group player;
private _out = [];
{
    (_x getVariable [QGVAR(laser), []]) params [["_pos", []], ["_for", sideUnknown]];
    if (_pos isEqualTo [] || _for isNotEqualTo _side) then {continue};
    if (isNull ([_x] call EFUNC(flight,crewLead))) then {continue};
    _out pushBack [_pos, LASER_MARKER, format ["LASER %1", ([_x] call EFUNC(flight,name)) # 0], FLIGHT_AMBER];
} forEach (entities [[GVAR(base)], []]);
_out
