#include "script_component.hpp"
/*
 * Author: YonV
 * Presses a device key on the walking view, by its keybind (owner,
 * 2026-12-06; DESIGN_OS.md section 3): F1-F4 the app keys, F5 / F6 up / down,
 * F7 / F8 left / right (numpad layout: numpad 1-8).
 *
 * - WHILE THE RADIO APP IS OPEN on the phone or side device, F1-F4 and the
 *   left / right keys are its soft keys and its cursor (FUNC(radioKey)).
 * - A QUESTION ON THE STRIP takes F1-F4 for its answers, and left / right for
 *   a yes / no (tacbft_tacpad_fnc_askKey). Shift + up / down page it
 *   (FUNC(replyPage)).
 * - ANOTHER ADDON MAY HOLD F1-F4 and left / right while it is on
 *   (GVAR(buttonHooks); the watch HUD).
 * - OTHERWISE: an app key shows the page of the app set for it (SETTINGS >
 *   KEYS, a set for the phone and one for the flight panels), again for the map;
 *   LEFT and RIGHT show the player's app while they are held (FUNC(lookStart),
 *   FUNC(lookEnd); user, 2026-12-13); UP / DOWN zoom the map in / out
 *   (FUNC(overlayZoom); user, 2026-12-20). What up / down did in a page is on
 *   Shift + up / down and Alt + the wheel (FUNC(overlayPageKey)).
 * - TWO FLIGHT PANELS (user, 2026-12-24): F1-F4 the F-key panel's apps,
 *   the arrow keys its arrows (pick, scroll, back, deeper), Shift + F1 / F2
 *   the map panel's zoom, Shift + F3 / F4 its app before / after
 *   (FUNC(sideKey)). The map panel's four keys are Alt + F1-F4, their own
 *   keybinds.
 *
 * BY KEYBIND ONLY. The walking view is a title layer, which takes no mouse, so
 * the buttons cannot be clicked. A press does something only while the walking
 * view is up.
 *
 * Arguments:
 * 0: Button: 0-3 F1-F4, KEY_INDEX_LEFT, KEY_INDEX_RIGHT, KEY_INDEX_UP,
 *    KEY_INDEX_DOWN <NUMBER>
 *
 * Return Value:
 * Handled - the key is consumed <BOOL>
 *
 * Example:
 * [0] call tacbft_devices_fnc_overlayButton
 *
 * Public: No
 */

params [["_index", -1, [0]]];

if (isNull (uiNamespace getVariable [QGVAR(overlayDisplay), displayNull])) exitWith {false};
// The boot screen takes no key (FUNC(boot)).
if (CBA_missionTime < GVAR(bootUntil)) exitWith {true};
// A hint card up takes the press and closes (FUNC(tipSmall)).
if ([] call FUNC(tipSmallClose)) exitWith {true};

private _printed = _index >= 0 && _index <= KEY_INDEX_RIGHT;

// UP goes back to the map from the RADIO app too.
if (GVAR(radioOpen) && _index isEqualTo KEY_INDEX_UP) exitWith {
    [false] call FUNC(radioApp);
    [[] call FUNC(overlaySlot), PAGE_MAP] call FUNC(overlayPageSet)
};
if (GVAR(radioOpen)) exitWith {
    _printed && {[_index] call FUNC(radioKey)}
};

// A QUESTION ON THE STRIP HAS ITS KEYS (user, 2026-11-06; 2026-12-06: yes / no
// on left / right). With nothing waiting they are the player's own.
if (_printed && {!isNil QEFUNC(tacpad,askKey)} && {[_index] call EFUNC(tacpad,askKey)}) exitWith {
    [] call FUNC(overlayTick);
    true
};

// ANOTHER ADDON MAY HOLD THE KEYS (2026-11-07: the watch HUD - while a watch
// profile is on, F1-F4 are report, cycle, all off, squad view): GVAR(buttonHooks),
// id -> code called with [index] that answers whether it took the press.
private _hooked = false;
if (_printed) then {
    {
        if ([_index] call _y) exitWith {_hooked = true};
    } forEach GVAR(buttonHooks);
};
if (_hooked) exitWith {
    [] call FUNC(overlayTick);
    true
};

// TWO FLIGHT PANELS: the apps and the map (FUNC(sideKey)).
if ([_index] call FUNC(sideKey)) exitWith {true};

// THE APP KEYS (owner, 2026-12-06: "f1-4 stay as app keys"): the page of the
// app set for the key. The MSG key's app is TAC//MSG, whose page is the MSG
// tile (the same id, MSG_APP).
if (_index >= 0 && _index < BUTTON_F_COUNT) exitWith {
    private _slot = [] call FUNC(overlaySlot);
    private _app = ([_slot max 0] call FUNC(keyValues)) param [_index, ""];
    if (_app isEqualTo "") exitWith {false};
    // REPORTS has no page: TAC//MSG opens on its card picker.
    if (_app isEqualTo REPORTS_APP) exitWith {
        ["", "", true] call EFUNC(tacpad,composeOpen);
        true
    };
    private _page = [_app, PAGE_MAP] select ((GVAR(pages) param [_slot, PAGE_MAP]) isEqualTo _app);
    [_slot, _page] call FUNC(overlayPageSet)
};

// One device: the arrows zoom and look.
if (_index in [KEY_INDEX_UP, KEY_INDEX_DOWN]) exitWith {[_index] call FUNC(overlayZoom)};
if (_index in LOOK_KEYS) exitWith {[_index] call FUNC(lookStart)};
false
