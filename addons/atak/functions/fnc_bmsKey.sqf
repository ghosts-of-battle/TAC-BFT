#include "script_component.hpp"
/*
 * Author: YonV
 * A key on the battle management handheld's full screen (FUNC(bmsOpen)):
 * pressed on the keyboard by the device's own binds (FUNC(keyDown)) or
 * clicked on the frame's printed keys (FUNC(onLoad)). As on its walking view:
 *
 * - F1-F4, THE APP KEYS: the app set for the key (SETTINGS > KEYS), in the
 *   pane; pressed again it closes. TAC//MSG is MSG (the shared CHAT), C2 the
 *   squad view, a map tool its pane.
 * - UP / DOWN zoom the map.
 * - LEFT / RIGHT: yes / no to a question up; else the app before / after,
 *   from the map through BMS_CYCLE. With MSG open the arrows are MSG's
 *   (tacbft_tacpad_fnc_chatKey).
 *
 * Arguments:
 * 0: App key slot 0-7, or "up", "down", "left", "right" <NUMBER, STRING>
 * 1: The full screen <DISPLAY>
 *
 * Return Value:
 * Handled <BOOL>
 *
 * Example:
 * [0, _display] call tacbft_atak_fnc_bmsKey
 *
 * Public: No
 */

params [["_key", -1, [0, ""]], ["_display", displayNull, [displayNull]]];

if (isNull _display) exitWith {false};

// A TWO-ANSWER QUESTION UP takes LEFT / RIGHT as yes / no (tacbft_tacpad_fnc_askKey).
if (_key in ["left", "right"] && {!isNil QEFUNC(tacpad,askKey)} && {[[FKEY_ASK_YES, FKEY_ASK_NO] select (_key isEqualTo "right")] call EFUNC(tacpad,askKey)}) exitWith {true};

// MSG OPEN: the arrows are its (up / down the thread, left / right the channel).
if (_key isEqualType "" && {(uiNamespace getVariable [QEGVAR(tacpad,appCurrent), ""]) isEqualTo APP_READER} && {[_key] call EFUNC(tacpad,chatKey)}) exitWith {true};

if (_key isEqualType 0) exitWith {
    // A handheld has F1-F4 only: the large devices' F5-F8 binds do nothing here.
    if (_key < 0 || {_key >= count BMS_KEY_VARS}) exitWith {true};
    private _app = missionNamespace getVariable [BMS_KEY_VARS select _key, ""];
    if (_app isEqualTo "") exitWith {true};
    // A map tool: the pane that holds it.
    if ((_app find FKEY_TOOL_PREFIX) isEqualTo 0) exitWith {
        private _tool = _app select [count FKEY_TOOL_PREFIX];
        private _panes = (TOOL_PANELS select {_tool in (_x # 1)}) apply {_x # 0};
        if (_tool isEqualTo BMS_TOOL_CONTACTS) then {_panes = [BMS_TOOL_CONTACTS]};
        if (_panes isNotEqualTo []) then {[_display, _panes # 0] call FUNC(press)};
        true
    };
    private _pane = (createHashMapFromArray BMS_KEY_PANES) getOrDefault [_app, ""];
    if (_pane isNotEqualTo "") exitWith {
        [_display, _pane] call FUNC(press);
        true
    };
    // Any other app, in the pane; pressed again, it closes.
    if (_app isEqualTo (uiNamespace getVariable [QEGVAR(tacpad,appCurrent), ""])) exitWith {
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
    private _list = [""] + BMS_CYCLE;
    private _count = count _list;
    private _now = [GVAR(appOpen), GVAR(panel)] select (GVAR(panel) isNotEqualTo "");
    private _at = (_list find _now) max 0;
    private _next = _list select ((_at + ([-1, 1] select (_key isEqualTo "right")) + _count) mod _count);
    // The map: everything shut ("home").
    [_display, [_next, "home"] select (_next isEqualTo "")] call FUNC(press);
    true
};

false
