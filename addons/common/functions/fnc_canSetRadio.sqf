#include "script_component.hpp"
/*
 * Author: YonV
 * Whether this player may set a radio's frequency (user, 2026-12-13: "only
 * admins should be able to set rto's when we have paclk or roles set up"). With
 * a radio plan (FUNC(radioPlan)) or a PAC in the mission the frequencies are the
 * unit's, and only an admin changes them; with neither, everyone sets their own.
 * For TAC-BFT's screens: the voice mod's own radio screen is not touched.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * May set frequencies <BOOL>
 *
 * Example:
 * [] call tacbft_common_fnc_canSetRadio
 *
 * Public: Yes
 */

if (!hasInterface || {isNull player}) exitWith {false};
private _planned = ([] call FUNC(radioPlan)) isNotEqualTo [];
private _pac = !isNil QEFUNC(pac,whenReady)
    || {count (missionNamespace getVariable ["tacbft_pac_structure", createHashMap]) > 0};
if (!_planned && !_pac) exitWith {true};
(player getVariable [QGVAR(isAdmin), false]) isEqualTo true
