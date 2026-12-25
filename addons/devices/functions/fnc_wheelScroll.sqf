#include "script_component.hpp"
/*
 * Author: YonV
 * Alt + the mouse wheel scrolls the open workspace up and down (owner,
 * 2026-12-06: "key + scroll wheel to move in the app up and down"; DESIGN_OS.md
 * section 3.3): the same as the up / down keys - on the tablet the open app's
 * screen (FUNC(softKey)), on the walking view its page (FUNC(overlayPageKey)).
 * Without Alt held (FUNC(altTrack)) the wheel is left alone.
 *
 * Not run in game: whether the wheel also steps the action menu while Alt is
 * held is not checked.
 *
 * Arguments (MouseZChanged):
 * 0: Display <DISPLAY>
 * 1: Scroll, positive away from the player <NUMBER>
 *
 * Return Value:
 * Handled <BOOL>
 *
 * Example:
 * _display displayAddEventHandler ["MouseZChanged", {_this call tacbft_devices_fnc_wheelScroll}]
 *
 * Public: No
 */

params ["", ["_scroll", 0, [0]]];

if (!(GVAR(modsHeld) select 2) || _scroll isEqualTo 0) exitWith {false};

private _index = [KEY_INDEX_DOWN, KEY_INDEX_UP] select (_scroll > 0);
if (!isNull (uiNamespace getVariable [QGVAR(display), displayNull])) exitWith {
    [_index] call FUNC(softKey)
};
[_index] call FUNC(overlayPageKey)
