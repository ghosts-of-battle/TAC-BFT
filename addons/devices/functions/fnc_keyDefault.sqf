#include "script_component.hpp"
/*
 * Author: YonV
 * A device key's default, the F row (KEY_LAYOUT_TABLE). Every addon registering one of
 * these keys asks here, so Configure Addons' DEFAULT button resets to the
 * layout in use.
 *
 * Arguments:
 * 0: Keybind action id, as CBA_fnc_addKeybind takes it <STRING>
 * 1: Fallback, for an action the layout does not name <ARRAY>
 *
 * Return Value:
 * [key, [shift, ctrl, alt]] <ARRAY>
 *
 * Example:
 * [QGVAR(button_up)] call tacbft_devices_fnc_keyDefault
 *
 * Public: Yes
 */

params [["_action", "", [""]], ["_fallback", [KEY_NONE, KEYBIND_NO_MODS], [[]]]];

GVAR(keyDefaults) getOrDefault [toLower _action, _fallback]
