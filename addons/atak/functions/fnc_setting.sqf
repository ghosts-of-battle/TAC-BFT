#include "script_component.hpp"
/*
 * Author: YonV
 * Writes one of the ATAK's settings - the player's own CBA setting, kept like
 * every setting the battle management system's SETTINGS writes
 * (tacbft_tacpad_apps_fnc_setSetting: a setting the server forces stays, with
 * one RPT line). The ATAK redraws itself from it on its next tick.
 *
 * Arguments:
 * 0: Setting name <STRING>
 * 1: Value <ANY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [QGVAR(heading), true] call tacbft_atak_fnc_setting
 *
 * Public: No
 */

params [["_name", "", [""]], ["_value", nil]];

if (_name isEqualTo "" || {isNil "_value"}) exitWith {};
[_name, _value, false] call EFUNC(tacpad_apps,setSetting);
