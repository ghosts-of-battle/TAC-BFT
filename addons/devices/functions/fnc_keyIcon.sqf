#include "script_component.hpp"
/*
 * Author: YonV
 * The icon for a key label (user, 2026-12-24: "a set of icons" for what the F
 * keys do; FUNC(hintWords), FUNC(hintDraw)). An app by its id - an app from
 * another mod by the icon in its CfgTacbftApps class - a map tool by its key
 * value ("tool:draw"), a key action by its id ("zoom_in"). The map and BFT are
 * the map icon.
 *
 * Arguments:
 * 0: App id, tool key value or action id <STRING>
 *
 * Return Value:
 * Icon path, "" when there is none <STRING>
 *
 * Example:
 * ["tool:draw"] call tacbft_devices_fnc_keyIcon
 *
 * Public: No
 */

params [["_id", "", [""]]];

if (_id find TOOL_KEY_PREFIX isEqualTo 0) then {_id = _id select [count TOOL_KEY_PREFIX]};
_id = (createHashMapFromArray KEY_ICON_AS) getOrDefault [_id, _id];
if (_id in KEY_ICON_IDS) exitWith {format [KEY_ICON_FILE, KEY_ICON_DIR, _id]};
getText (configFile >> CFG_APPS >> _id >> "icon")
