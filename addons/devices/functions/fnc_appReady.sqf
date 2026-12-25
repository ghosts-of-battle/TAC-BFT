#include "script_component.hpp"
/*
 * Author: YonV
 * Whether a tablet key's value opens something now: a map tool that is registered,
 * or an app that is, and that the player may open.
 *
 * Arguments:
 * 0: App id or "tool:" id <STRING>
 *
 * Return Value:
 * It opens <BOOL>
 *
 * Example:
 * ["tool:nav"] call tacbft_devices_fnc_appReady
 *
 * Public: No
 */

params [["_value", "", [""]]];

if (_value isEqualTo "") exitWith {false};
if (_value find TOOL_KEY_PREFIX isEqualTo 0) exitWith {(_value select [count TOOL_KEY_PREFIX]) in GVAR(mfTools)};
_value isEqualTo MSG_APP || {_value in EGVAR(tacpad,appHandlers) && {[_value] call EFUNC(tacpad,appAllowed)}}
