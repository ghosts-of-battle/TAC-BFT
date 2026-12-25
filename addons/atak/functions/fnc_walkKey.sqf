#include "script_component.hpp"
/*
 * Author: YonV
 * The battle management system's device keys while the ATAK's walking view is
 * up (owner, 2026-12-24: the same F keys on the ATAK): an app key brings the
 * full screen up on that key's app, up / down zoom the walking map
 * (FUNC(fkey)). Hung on the mission display; with no ATAK walking view, or
 * under a dialog, it does nothing and takes nothing.
 *
 * Arguments (display KeyDown):
 * 0: Display <DISPLAY>
 * 1: DIK code <NUMBER>
 * 2: Shift <BOOL>
 * 3: Ctrl <BOOL>
 * 4: Alt <BOOL>
 *
 * Return Value:
 * Handled <BOOL>
 *
 * Example:
 * (findDisplay 46) displayAddEventHandler ["KeyDown", {_this call tacbft_atak_fnc_walkKey}]
 *
 * Public: No
 */

params ["", ["_key", 0, [0]], ["_shift", false, [false]], ["_ctrl", false, [false]], ["_alt", false, [false]]];

if (dialog || {isNull (uiNamespace getVariable [QGVAR(walkDisplay), displayNull])}) exitWith {false};
private _pressed = [_key, [_shift, _ctrl, _alt]];
private _at = FKEY_BINDS findIf {
    private _bind = [TACBFT_CATEGORY, format ["%1_%2", QEGVAR(devices,button), _x # 0]] call CBA_fnc_getKeybind;
    !isNil "_bind" && {_pressed in (_bind param [8, [], [[]]])}
};
if (_at < 0) exitWith {false};
[(FKEY_BINDS # _at) # 1] call FUNC(fkey)
