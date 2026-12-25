#include "script_component.hpp"
/*
 * Author: YonV
 * The Hatchet H-60 whose cockpit the player sits in, as its pilot or copilot: the
 * two seats with its screens. The crew in the back has none and keeps its devices.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * The aircraft, objNull for none or with the link switched off <OBJECT>
 *
 * Example:
 * private _vehicle = [] call tacbft_hatchet_fnc_aircraft
 *
 * Public: No
 */

if (!GVAR(on) || GVAR(prefix) isEqualTo "" || isNull player) exitWith {objNull};
private _vehicle = objectParent player;
if (isNull _vehicle || {!alive _vehicle} || {!(_vehicle isKindOf GVAR(base))}) exitWith {objNull};
[objNull, _vehicle] select (player isEqualTo driver _vehicle || {(_vehicle unitTurret player) isEqualTo COPILOT_TURRET})
