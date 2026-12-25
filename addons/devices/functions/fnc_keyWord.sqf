#include "script_component.hpp"
/*
 * Author: YonV
 * The word for what an app key opens (FUNC(keyValues)): the app's short name or
 * the map tool's label; "" for a key with nothing on it, or a tool no loaded
 * addon has.
 *
 * Arguments:
 * 0: App id, or TOOL_KEY_PREFIX and a tool's id <STRING>
 *
 * Return Value:
 * Word <STRING>
 *
 * Example:
 * ["tool:draw"] call tacbft_devices_fnc_keyWord
 *
 * Public: No
 */

params [["_value", "", [""]]];

if (_value isEqualTo "") exitWith {""};
if (_value find TOOL_KEY_PREFIX != 0) exitWith {[_value] call FUNC(appName)};
private _tool = _value select [count TOOL_KEY_PREFIX];
if (_tool isEqualTo MF_TOOL_MORE) exitWith {MF_HINT_MORE};
(GVAR(mfTools) getOrDefault [_tool, [""]]) # 0
