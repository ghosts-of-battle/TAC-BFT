#include "script_component.hpp"
/*
 * Author: YonV
 * While there is a nav route: the point you reach is done and nav goes on to
 * the next, or ends at the last. Reached is NAV_REACHED_M on foot and
 * NAV_REACHED_VEHICLE_M in a vehicle, or what you cover in one tick if that is
 * more. A unit that is gone is dropped the same way.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_draw_fnc_navTick
 *
 * Public: No
 */

if (GVAR(navRoute) isEqualTo [] || {GVAR(navGrab) isNotEqualTo []}) exitWith {};
private _me = call CBA_fnc_currentUnit;
private _vehicle = vehicle _me;
private _reach = ([NAV_REACHED_VEHICLE_M, NAV_REACHED_M] select (_vehicle isEqualTo _me)) max (vectorMagnitude velocity _vehicle * NAV_TICK);
private _at = [GVAR(navRoute) # 0] call FUNC(rbPos);
if (_at isNotEqualTo [] && {_me distance2D _at > _reach}) exitWith {};
[GVAR(navRoute) select [1]] call FUNC(navStore);
