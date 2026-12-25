#include "script_component.hpp"
/*
 * Author: YonV
 * Keeps which of Shift, Ctrl and Alt are held, on the tablet and walking: Alt
 * for Alt + the mouse wheel (FUNC(wheelScroll)), all three for the radio
 * modifiers, which turn the key labels into nets the moment they go down
 * (FUNC(keyNets)).
 *
 * Arguments:
 * 0: KeyDown's or KeyUp's own arguments <ARRAY>
 * 1: Down <BOOL>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_this, true] call tacbft_devices_fnc_altTrack
 *
 * Public: No
 */

params [["_event", [], [[]]], ["_down", false, [false]]];
_event params ["", ["_key", 0, [0]], ["_shift", false, [false]], ["_ctrl", false, [false]], ["_alt", false, [false]]];

private _held = [_shift, _ctrl, _alt];
private _at = [[DIK_LSHIFT, DIK_RSHIFT], [DIK_LCONTROL, DIK_RCONTROL], [DIK_LMENU, DIK_RMENU]] findIf {_key in _x};
if (_at >= 0) then {_held set [_at, _down]};
if (_held isEqualTo GVAR(modsHeld)) exitWith {};

private _was = [[] call FUNC(keyNets), GVAR(modsHeld) # 0];
GVAR(modsHeld) = _held;
if ([[] call FUNC(keyNets), _held # 0] isEqualTo _was) exitWith {};

// The labels now, not at the next tick.
private _tablet = uiNamespace getVariable [QGVAR(display), displayNull];
if (!isNull _tablet) exitWith {[_tablet, [true] call FUNC(hintWords)] call FUNC(hintDraw)};
{
    private _display = uiNamespace getVariable [OVERLAY_DISPLAY_VARS select _forEachIndex, displayNull];
    [_display, [false, _forEachIndex] call FUNC(hintWords)] call FUNC(hintDraw);
} forEach GVAR(overlayUp);
