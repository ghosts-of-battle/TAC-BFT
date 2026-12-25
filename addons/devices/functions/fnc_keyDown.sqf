#include "script_component.hpp"
/*
 * Author: YonV
 * The keyboard while the tablet is up (owner, 2026-12-06; DESIGN_OS.md
 * section 3).
 *
 * CBA'S KEYS DO NOT REACH THE MISSION DISPLAY UNDER A DIALOG, so every TAC-BFT key
 * that means something on the tablet is matched here against the player's own
 * binding (CBA_fnc_getKeybind - a rebound key works rebound):
 *
 *   app keys F1-F4                   open / close the app set for the key (FUNC(softKey))
 *   up / down (F5 / F6)              scroll the open app, zoom the map (FUNC(softKey))
 *   left / right (F7 / F8)           the app before / after; yes / no (FUNC(softKey))
 *   select net 1-8 (Ctrl + F1-F8)    that net button becomes the active net
 *   mute net 1-8 (Ctrl + Shift)      mutes / unmutes it
 *   tablet key (unbound)             closes the tablet
 *   radio app key (unbound)          opens or closes the tablet's RADIO app
 *   tab keys (unbound)               RADIO's previous / next tab while it is open
 *   TIC key (F11)                    TROOPS IN CONTACT, only that - also while typing
 *   other addons' keys               GVAR(tabletKeys): [action, code, also while
 *                                    typing] - TAC-VOIP's answer / decline (also
 *                                    while typing) and call camera; the code is
 *                                    called with [RADIO is the open app] and
 *                                    answers handled
 *
 * THE KEYBOARD'S ARROW KEYS ARE NOT TAKEN.
 *
 * TYPING COMES FIRST. TAC//MSG, TAC//PAC and RADIO's search draw text boxes on
 * this dialog, so while a text box has focus every key is the box's - numpad
 * digits included.
 *
 * ENTER NEVER CLOSES THE DEVICE. A dialog with no default button closes on
 * Enter, which closed the whole tablet from a one-line text box. Enter is
 * swallowed here, except in a multi-line box, where it is a new line.
 *
 * Hung on the dialog by FUNC(onLoad), so it is only ever live while a device is
 * up. Consumed when acted on, so the dialog does not also see the press.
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
 * _display displayAddEventHandler ["KeyDown", {_this call tacbft_devices_fnc_keyDown}]
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]], ["_key", 0, [0]], ["_shift", false, [false]], ["_ctrl", false, [false]], ["_alt", false, [false]]];

private _focus = focusedCtrl _display;
private _typing = !isNull _focus && {ctrlType _focus isEqualTo CT_EDIT};

private _pressed = [_key, [_shift, _ctrl, _alt]];
private _fnc_bound = {
    params ["_action"];
    private _bind = [TACBFT_CATEGORY, _action] call CBA_fnc_getKeybind;
    !isNil "_bind" && {_pressed in (_bind param [8, [], [[]]])}
};

// ENTER NEVER CLOSES THE DEVICE BY ITSELF - a dialog with no default button
// closes on it - so it is swallowed; in a multi-line box it is a new line.
// A player who binds the tablet key to Enter himself still gets it closing
// the tablet; the mod never binds Enter (user, 2026-11-01).
if (_key in [DIK_RETURN, DIK_NUMPADENTER]) exitWith {
    if (_typing) exitWith {(ctrlStyle _focus) % (2 * ST_MULTI) < ST_MULTI};
    if ([QGVAR(tabletKey)] call _fnc_bound) then {[] call FUNC(close)};
    true
};
// TROOPS IN CONTACT WORKS IN EVERY VIEW AND APP (user, 2026-12-05; "f11
// always tic", 2026-12-06), a text box with focus included - an F key types
// nothing. So do other addons' keys marked for it (GVAR(tabletKeys): TAC-VOIP's
// answer and decline).
private _always = [
    [QEGVAR(tacpad_apps,ticKey), {
        if (isNil QEFUNC(tacpad_apps,ticSend)) exitWith {false};
        [true] call EFUNC(tacpad_apps,ticSend);
        true
    }]
] + ((GVAR(tabletKeys) select {_x param [2, false]}) apply {[_x select 0, _x select 1]});
private _alwaysAt = _always findIf {[_x select 0] call _fnc_bound};
if (_alwaysAt > -1) exitWith {[] call ((_always select _alwaysAt) select 1)};

if (_typing) exitWith {false};

private _radioOpen = (uiNamespace getVariable [QEGVAR(tacpad,appCurrent), ""]) isEqualTo "radio";
private _handled = false;
// SELECT NET 1-8, the numbers on the tablet's net row - before the device keys,
// so a radio key is never taken for the app key it shares (Ctrl + F2, F2).
for "_i" from 1 to NET_SELECT_KEYS do {
    // Ctrl + Shift + the key mutes it (2026-12-06); checked first, as select
    // is the same key with Ctrl alone.
    // A radio key is the radio's even when the radio refuses it: never passed
    // on to open the app under it (user, 2026-12-24, flight tablet: "Control
    // F2 ... instead, it's opening the drawing marker app").
    if ([format ["%1_%2", QGVAR(netMute), _i]] call _fnc_bound) exitWith {
        [_i] call FUNC(netMute);
        _handled = true;
    };
    if ([format ["%1_%2", QGVAR(netSelect), _i]] call _fnc_bound) exitWith {
        [_i, true] call FUNC(netSelect);
        _handled = true;
    };
};

if (_handled) exitWith {true};

{
    _x params ["_action", "_code"];
    if ([_action] call _fnc_bound) exitWith {
        _handled = [_radioOpen] call _code;
    };
} forEach [
    // THE DEVICE KEYS (owner, 2026-12-06; 2026-12-24): F1-F4 the app keys, up /
    // down scroll, left / right the app before / after (FUNC(softKey)).
    [QGVAR(button_F1), {[0] call FUNC(softKey)}],
    [QGVAR(button_F2), {[1] call FUNC(softKey)}],
    [QGVAR(button_F3), {[2] call FUNC(softKey)}],
    [QGVAR(button_F4), {[3] call FUNC(softKey)}],
    [QGVAR(button_F5), {[KEY_INDEX_F5] call FUNC(softKey)}],
    [QGVAR(button_F6), {[KEY_INDEX_F5 + 1] call FUNC(softKey)}],
    [QGVAR(button_F7), {[KEY_INDEX_F5 + 2] call FUNC(softKey)}],
    [QGVAR(button_F8), {[KEY_INDEX_F5 + 3] call FUNC(softKey)}],
    [QGVAR(button_up), {[KEY_INDEX_UP] call FUNC(softKey)}],
    [QGVAR(button_down), {[KEY_INDEX_DOWN] call FUNC(softKey)}],
    [QGVAR(button_left), {[KEY_INDEX_LEFT] call FUNC(softKey)}],
    [QGVAR(button_right), {[KEY_INDEX_RIGHT] call FUNC(softKey)}],
    [QGVAR(tabletKey), {[] call FUNC(close)}],
    // Map zoom in / out (FUNC(mfKey)): the map, with no app open.
    [QGVAR(mapZoomIn), {[uiNamespace getVariable [QGVAR(display), displayNull], KEY_INDEX_UP] call FUNC(mfKey)}],
    [QGVAR(mapZoomOut), {[uiNamespace getVariable [QGVAR(display), displayNull], KEY_INDEX_DOWN] call FUNC(mfKey)}],
    [QGVAR(radioAppKey), {
        params ["_open"];
        if (_open) then {[] call EFUNC(tacpad,appClose)} else {["radio", [], true] call EFUNC(tacpad,openApp)};
        true
    }],
    [QGVAR(tabPrev), {
        params ["_open"];
        _open && {[-1] call FUNC(tabletRadioTab)}
    }],
    [QGVAR(tabNext), {
        params ["_open"];
        _open && {[1] call FUNC(tabletRadioTab)}
    }]
] + ((GVAR(tabletKeys) select {!(_x param [2, false])}) apply {[_x select 0, _x select 1]});
_handled
