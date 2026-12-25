#include "script_component.hpp"
/*
 * Author: YonV
 * Closes the pop-up hint on screen for good, the tablet's or a small device's
 * (FUNC(tipShow), FUNC(tipSmall)), and with HINTS OFF turns them all off
 * (tacbft_devices_tipsOn).
 *
 * Arguments:
 * 0: Turn every hint off <BOOL> (optional, default false)
 *
 * Return Value:
 * None
 *
 * Example:
 * [false] call tacbft_devices_fnc_tipClose
 *
 * Public: No
 */

params [["_off", false, [false]]];

private _tablet = uiNamespace getVariable [QGVAR(display), displayNull];
private _id = if (isNull _tablet) then {GVAR(tipSmallId)} else {_tablet getVariable [QGVAR(tip), ""]};
if (_id isNotEqualTo "") then {
    private _seen = +(profileNamespace getVariable [TIPS_SEEN_PROFILE, []]);
    _seen pushBackUnique _id;
    profileNamespace setVariable [TIPS_SEEN_PROFILE, _seen];
    saveProfileNamespace;
};
if (_off && {!isNil QEFUNC(tacpad_apps,setSetting)}) then {[QGVAR(tipsOn), false, false] call EFUNC(tacpad_apps,setSetting)};
if (isNull _tablet) exitWith {[] call FUNC(tipSmall)};
// The card goes now, whatever the setting's change does later.
_tablet setVariable [QGVAR(tip), ""];
[_tablet] call FUNC(tipShow);
