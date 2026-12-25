#include "script_component.hpp"
/*
 * Author: YonV
 * The ACRE radios mounted in the racks the player's seat can reach, in use or
 * not (user, 2026-12-24: "I need to edit the racks that are in the vehicle").
 * ACRE lists a rack radio as the player's only once he uses it; a press on one
 * starts using it (FUNC(acreUseRack)).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Radio ids <ARRAY>
 *
 * Example:
 * [] call tacbft_common_fnc_acreSeatRacks
 *
 * Public: No
 */

private _unit = call CBA_fnc_currentUnit;
private _vehicle = objectParent _unit;
if (isNull _vehicle || {isNil "acre_sys_rack_fnc_isRackAccessible"}) exitWith {[]};
private _out = [];
{
    private _mounted = [[_x] call acre_api_fnc_getMountedRackRadio] param [0, "", [""]];
    if (_mounted isNotEqualTo "" && {[_x, _unit, _vehicle] call acre_sys_rack_fnc_isRackAccessible}) then {_out pushBack _mounted};
} forEach ([[_vehicle] call acre_api_fnc_getVehicleRacks] param [0, [], [[]]]);
_out
