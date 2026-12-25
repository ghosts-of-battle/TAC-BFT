#include "script_component.hpp"
/*
 * Author: YonV
 * Is the player in an aircraft's crew - pilot, copilot, gunner or cabin -
 * where the walking view is the flying view (the side devices, carried or
 * not) and the tablet key opens the aircraft's vehicle tablet, the focused
 * view? A parachute is an Air to the engine and not an aircraft
 * (VEHICLE_TABLET_EXCLUDED).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * In an aircraft <BOOL>
 *
 * Example:
 * [] call tacbft_devices_fnc_overlayFlying
 *
 * Public: No
 */

if (isNull player) exitWith {false};
private _vehicle = objectParent player;
!isNull _vehicle
&& {_vehicle isKindOf FLY_KIND}
&& {(VEHICLE_TABLET_EXCLUDED findIf {_vehicle isKindOf _x}) < 0}
