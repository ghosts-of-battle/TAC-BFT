#include "script_component.hpp"
/*
 * Author: YonV
 * The NAV page's arrow (GVAR(pageArrows), docs/new/PLAN_ATAK_STYLE.md step
 * 18): the turn to the NAV TO target from where you, or your vehicle, face -
 * 0 straight ahead, clockwise. A unit target follows him.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Degrees 0-360, or -1 with no target <NUMBER>
 *
 * Example:
 * [] call tacbft_devices_fnc_navPageArrow
 *
 * Public: No
 */

if (isNil QEFUNC(draw,rbPos)) exitWith {PAGE_ARROW_NONE};
private _nav = missionNamespace getVariable [QEGVAR(draw,navTo), []];
if (_nav isEqualTo []) exitWith {PAGE_ARROW_NONE};
private _at = [_nav] call EFUNC(draw,rbPos);
if (_at isEqualTo []) exitWith {PAGE_ARROW_NONE};
private _unit = call CBA_fnc_currentUnit;
((_unit getDir [_at # 0, _at # 1, 0]) - getDir (vehicle _unit) + PAGE_TURN_FULL) % PAGE_TURN_FULL
