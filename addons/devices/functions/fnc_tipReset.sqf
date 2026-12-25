#include "script_component.hpp"
/*
 * Author: YonV
 * SHOW ALL HINTS AGAIN (SETTINGS > SETUP): turns the pop-up hints on and forgets
 * which ones the player has closed.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_devices_fnc_tipReset
 *
 * Public: No
 */

profileNamespace setVariable [TIPS_SEEN_PROFILE, []];
saveProfileNamespace;
if (!isNil QEFUNC(tacpad_apps,setSetting)) then {[QGVAR(tipsOn), true] call EFUNC(tacpad_apps,setSetting)};
["HINTS", "Every hint shows again."] call EFUNC(notify,notify);
