#include "script_component.hpp"
/*
 * Author: YonV
 * The battle management system's device keys on the ATAK (owner, 2026-12-24:
 * "I wanted the F keys, same F keys, to be available in the ATAK"), each the
 * ATAK's own answer:
 *
 *     F1 / F2         the first radio's channel back / on (FUNC(radioStep);
 *                     user, 2026-12-24); F3 / F4 the second radio's - TFAR or
 *                     ACRE only, nothing without them
 *     app key 5-8     (Shift + F1-F4) what the player set for that key
 *                     (tacbft_devices_fnc_keyPage, the BMS's own order): MSG is
 *                     CHAT, a map tool its ATAK panel, an ATAK app its button,
 *                     any other app opened in the pane; pressed again, it
 *                     closes. The apps are otherwise opened by their icons.
 *     CHAT open       the arrows are CHAT's: up / down the thread before /
 *                     after, left / right the channel before / after
 *                     (tacbft_tacpad_fnc_chatKey)
 *     up / down       zoom in / out, a pane open or not ("leave the arrows
 *                     being arrows again, up, down is the zoom in, zoom out")
 *     left / right    the panel before / after along the icon row; yes / no
 *                     while a two-answer question is up
 *
 * On the walking view F1-F4 step the radios too, app keys 5-8 bring the full
 * screen up on that key's app, and up / down zoom the walking map (the ATAK's
 * walking zoom setting).
 *
 * Arguments:
 * 0: The key - 0-7 an app key, or "up", "down", "left", "right" <NUMBER, STRING>
 * 1: The full screen, displayNull on the walking view <DISPLAY> (optional, default displayNull)
 *
 * Return Value:
 * Handled <BOOL>
 *
 * Example:
 * [0, _display] call tacbft_atak_fnc_fkey
 *
 * Public: No
 */

params [["_key", -1, [0, ""]], ["_display", displayNull, [displayNull]]];

// THE BMS HANDHELD'S FULL SCREEN (FUNC(bmsOpen)): its keys are its own, not the ATAK's.
if (GVAR(bms) && {!isNull _display}) exitWith {[_key, _display] call FUNC(bmsKey)};

// A TWO-ANSWER QUESTION UP takes F7 / F8 as yes / no (user, 2026-12-24: "they
// only yes or no when a yes or no question pops up"), as on the BMS devices
// (tacbft_tacpad_fnc_askKey); with none they are left / right.
if (_key in ["left", "right"] && {!isNil QEFUNC(tacpad,askKey)} && {[[FKEY_ASK_YES, FKEY_ASK_NO] select (_key isEqualTo "right")] call EFUNC(tacpad,askKey)}) exitWith {true};

// F1-F4: THE RADIOS, walking or full screen. Taken with or without a radio, so
// the key never falls through to the game's unit select.
private _radioKey = [-1, _key] select (_key isEqualType 0);
if (_radioKey >= 0 && _radioKey < FKEY_RADIO_KEYS) exitWith {
    [floor (_radioKey / 2), [-1, 1] select (_radioKey mod 2)] call FUNC(radioStep);
    true
};

// THE WALKING VIEW.
if (isNull _display) exitWith {
    if (_key isEqualType "") exitWith {
        if !(_key in ["up", "down"]) exitWith {false};
        [ZOOM_SETTING, (ZOOM_NOW * ([1 / ZOOM_STEP, ZOOM_STEP] select (_key isEqualTo "up"))) max ZOOM_MIN min ZOOM_MAX] call FUNC(setting);
        true
    };
    if !([] call FUNC(toggle)) exitWith {false};
    [
        {!isNull (uiNamespace getVariable [QGVAR(screen), displayNull])},
        {[_this, uiNamespace getVariable [QGVAR(screen), displayNull]] call FUNC(fkey)},
        _key,
        FKEY_OPEN_WAIT
    ] call CBA_fnc_waitUntilAndExecute;
    true
};

// CHAT OPEN (TAC//MSG, the reader): the arrows are its - up / down the thread
// before / after, left / right the channel (tacbft_tacpad_fnc_chatKey).
if (_key isEqualType "" && {(uiNamespace getVariable [QEGVAR(tacpad,appCurrent), ""]) isEqualTo APP_READER} && {[_key] call EFUNC(tacpad,chatKey)}) exitWith {true};

private _current = uiNamespace getVariable [QEGVAR(tacpad,appCurrent), ""];

if (_key isEqualType 0) exitWith {
    if (isNil QEFUNC(devices,keyPage)) exitWith {false};
    private _app = (([] call EFUNC(devices,keyPage)) # 0) param [_key, ""];
    if (_app isEqualTo "") exitWith {true};
    // A map tool: the ATAK panel that holds it.
    if ((_app find FKEY_TOOL_PREFIX) isEqualTo 0) exitWith {
        private _tool = _app select [count FKEY_TOOL_PREFIX];
        private _at = TOOL_PANELS findIf {_tool in (_x # 1)};
        if (_at >= 0) then {[_display, (TOOL_PANELS # _at) # 0] call FUNC(press)};
        true
    };
    // MSG is CHAT; an app on the ATAK's own buttons is its button.
    if (_app isEqualTo FKEY_MSG_APP) then {_app = "chat"};
    if (((APPS + [MENU_ITEM]) findIf {(_x # 0) isEqualTo _app}) >= 0) exitWith {
        [_display, _app] call FUNC(press);
        true
    };
    // Any other app, in the pane; pressed again, it closes.
    if (_app isEqualTo _current) exitWith {
        [] call EFUNC(tacpad,appClose);
        true
    };
    [_display, ""] call FUNC(panel);
    [_app, [], true] call EFUNC(tacpad,openApp);
    true
};

if (_key in ["up", "down"]) exitWith {
    [_display, ["zoomIn", "zoomOut"] select (_key isEqualTo "down")] call FUNC(press);
    true
};

if (_key in ["left", "right"]) exitWith {
    private _row = TOOL_ROW;
    private _count = count _row;
    private _step = [-1, 1] select (_key isEqualTo "right");
    private _at = _row find GVAR(panel);
    // From no panel, right is the first and left the last.
    if (_at < 0) then {_at = [_count, -1] select (_step > 0)};
    [_display, _row select ((_at + _step + _count) mod _count)] call FUNC(press);
    true
};

false
