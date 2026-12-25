#include "script_component.hpp"
/*
 * Author: YonV
 * A device key on the tablet - clicked on the frame (FUNC(keyButtons)) or
 * pressed by its keybind (FUNC(keyDown)); owner, 2026-12-06, DESIGN_OS.md
 * section 3:
 *
 * - F1-F8, THE APP KEYS, open what the player set for that key - an app
 *   (TAC//MSG: the reader, O19; REPORTS: its card picker) or a map tool
 *   (FUNC(mfToolPress)) - or close it
 *   when it is already up (SETTINGS > KEYS; FUNC(keyPage): the page MORE turned to).
 * - LEFT / RIGHT ARE THE APP BEFORE / AFTER (user, 2026-12-24: on the large
 *   tablets "next and previous app"; FUNC(workspaces): the map, then the apps).
 *   A two-answer question waiting takes them as yes / no first
 *   (tacbft_tacpad_fnc_askKey); a mod that added calling may take them next
 *   (the "arrows" call hook: TAC-VOIP's call window steps round the corners).
 * - UP / DOWN ZOOM the map on the large tablets (FUNC(mfKey)); elsewhere they
 *   scroll the open app's screen (FUNC(scrollScreen)).
 *
 * Arguments:
 * 0: Key index - 0..3 = F1..F4, KEY_INDEX_LEFT, KEY_INDEX_RIGHT, KEY_INDEX_UP,
 *    KEY_INDEX_DOWN, KEY_INDEX_F5 .. + 3 = F5..F8 <NUMBER>
 *
 * Return Value:
 * Handled <BOOL>
 *
 * Example:
 * [0] call tacbft_devices_fnc_softKey
 *
 * Public: No
 */

params [["_index", -1, [0]]];

// The boot screen takes no key (FUNC(boot)).
if (CBA_missionTime < GVAR(bootUntil)) exitWith {true};
// Nor does the first boot setup (FUNC(setup)).
if (!isNull (uiNamespace getVariable [QGVAR(setupDisplay), displayNull])) exitWith {true};

// UP / DOWN zoom the map on the large tablets (FUNC(mfKey)).
if ([uiNamespace getVariable [QGVAR(display), displayNull], _index] call FUNC(mfKey)) exitWith {true};

private _current = uiNamespace getVariable [QEGVAR(tacpad,appCurrent), ""];

// The app keys: F1-F4 (indices 0-3) and F5-F8 (KEY_INDEX_F5 onwards).
private _slot = switch (true) do {
    case (_index >= 0 && _index < SOFT_KEY_COUNT): {_index};
    case (_index >= KEY_INDEX_F5 && _index < KEY_INDEX_F5 + SOFT_KEY_COUNT): {_index - KEY_INDEX_F5 + SOFT_KEY_COUNT};
    default {-1};
};
if (_slot >= 0) exitWith {
    private _app = (([] call FUNC(keyPage)) # 0) param [_slot, ""];
    if (_app isEqualTo "") exitWith {true};
    if (_app find TOOL_KEY_PREFIX isEqualTo 0) exitWith {
        [uiNamespace getVariable [QGVAR(display), displayNull], _app select [count TOOL_KEY_PREFIX]] call FUNC(mfToolPress);
        true
    };
    // TAC//MSG is the reader (O19; APP_OPEN_AS).
    if (((createHashMapFromArray APP_OPEN_AS) getOrDefault [_app, _app]) isEqualTo _current) exitWith {
        [] call EFUNC(tacpad,appClose);
        true
    };
    if (_app isEqualTo MSG_APP) exitWith {
        [] call EFUNC(tacpad,openReader);
        true
    };
    // REPORTS is TAC//MSG on its card picker.
    if (_app isEqualTo REPORTS_APP) exitWith {
        ["", "", true] call EFUNC(tacpad,composeOpen);
        true
    };
    [_app, [], true] call EFUNC(tacpad,openApp);
    true
};

if (_index in [KEY_INDEX_UP, KEY_INDEX_DOWN]) exitWith {
    private _step = [-1, 1] select (_index isEqualTo KEY_INDEX_DOWN);
    // With no app, the live tiles' page when there is more than one.
    if (_current isEqualTo "" && {[_step] call EFUNC(tacpad_apps,tilePageStep)}) exitWith {true};
    [_step] call FUNC(scrollScreen);
    true
};

if !(_index in [KEY_INDEX_LEFT, KEY_INDEX_RIGHT]) exitWith {false};

// A YES / NO waiting (user, 2026-12-24: F7 / F8 "only yes or no when a yes or
// no question pops up").
if (!isNil QEFUNC(tacpad,askKey) && {[_index] call EFUNC(tacpad,askKey)}) exitWith {true};
private _step = [-1, 1] select (_index isEqualTo KEY_INDEX_RIGHT);

// A mod that added calling may take them first (the "arrows" call hook,
// tacbft_tacpad_callHooks): TAC-VOIP steps its call window's corner while one
// is up (user, 2026-10-28).
if ([_step] call (EGVAR(tacpad,callHooks) getOrDefault ["arrows", {false}])) exitWith {true};

// The workspace before / after (FUNC(workspaces)): the map, then the apps.
private _list = [] call FUNC(workspaces);
private _count = count _list;
private _openAs = createHashMapFromArray APP_OPEN_AS;
private _at = (_list findIf {(_openAs getOrDefault [_x, _x]) isEqualTo _current}) max 0;
private _next = _list select ((_at + _step + _count) mod _count);
switch (true) do {
    case (_next isEqualTo ""): {[] call EFUNC(tacpad,appClose)};
    case (_next isEqualTo MSG_APP): {[] call EFUNC(tacpad,openReader)};
    default {[_next, [], true] call EFUNC(tacpad,openApp)};
};
true
