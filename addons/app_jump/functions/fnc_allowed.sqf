#include "script_component.hpp"
/*
 * Author: YonV
 * Whether a player may work the JUMP light (user, 2026-12-24: "all aircraft
 * crew and ... leaders. So squad leaders would have access to it"): in an
 * aircraft, in a crew seat, or the leader of his group in a passenger seat.
 * No roles: a leader is his group's leader. The app's MENU condition and the
 * server's check on a press (FUNC(srvLight)).
 *
 * Arguments:
 * 0: Unit, objNull the player <OBJECT> (optional, default objNull)
 *
 * Return Value:
 * Allowed <BOOL>
 *
 * Example:
 * [] call tacbft_app_jump_fnc_allowed
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]]];

if (isNull _unit) then {_unit = call CBA_fnc_currentUnit};
private _vehicle = objectParent _unit;
if (isNull _vehicle || {!(_vehicle isKindOf "Air")} || {isNil QEFUNC(tacpad,radialSeat)}) exitWith {false};
([_unit] call EFUNC(tacpad,radialSeat)) isEqualTo SEAT_AIR || {(leader group _unit) isEqualTo _unit}
