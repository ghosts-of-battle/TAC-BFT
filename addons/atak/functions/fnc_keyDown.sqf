#include "script_component.hpp"
/*
 * Author: YonV
 * The full screen's keys. CBA's keys do not reach the mission display under a
 * dialog, so each press is matched against the player's own bindings, as the
 * tablet does (tacbft_devices_fnc_keyDown):
 *
 *   ESC            the open panel closes first; an app the shell closed on
 *                  this same press keeps the screen up; else the screen closes
 *   Enter          in CHAT's message line, sends it (tacbft_tacpad_fnc_readerLineSend); in a
 *                  draw box (DRAW, MARKS) its own Enter; never closes the screen
 *   TIC key        TROOPS IN CONTACT (tacbft_tacpad_apps_fnc_ticSend)
 *   device keys    the battle management system's F keys, the ATAK's answer
 *                  to each (FUNC(fkey); owner, 2026-12-24)
 *   select / mute  net 1-8, the player's own binds
 *   Open ATAK, tablet key   close the screen
 *
 * A focused text box keeps every other key.
 *
 * Arguments:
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
 * _display displayAddEventHandler ["KeyDown", {_this call tacbft_atak_fnc_keyDown}]
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]], ["_key", 0, [0]], ["_shift", false, [false]], ["_ctrl", false, [false]], ["_alt", false, [false]]];

// ENTER: CHAT's line sends; a dialog with no default button would close on it.
if (_key in [DIK_RETURN, DIK_NUMPADENTER]) exitWith {
    // A draw box's Enter (DRAW's NAME OR NUMBER places, MARKS' label drops or
    // arms; tacbft_draw_fnc_barEdit): run here too, once a frame, in case the
    // screen's handler is the one that sees it (not checked in game).
    private _typing = focusedCtrl _display;
    if (!isNull _typing && {!isNil {_typing getVariable QEGVAR(draw,onEnter)}}) then {
        [_typing, _key] call (_typing getVariable QEGVAR(draw,onEnter));
    };
    // TAC//MSG's message line sends (tacbft_tacpad_fnc_phoneLine).
    if (!isNull _typing && {ctrlIDC _typing isEqualTo IDC_RD_INPUT}) then {[] call EFUNC(tacpad,readerLineSend)};
    true
};
if (_key isEqualTo DIK_ESCAPE) exitWith {
    if (GVAR(panel) isNotEqualTo "") exitWith {
        [_display, ""] call FUNC(panel);
        true
    };
    // The shell's ESC handler ran first and closed an app on this press.
    GVAR(appClosedFrame) isEqualTo diag_frameNo
};

private _pressed = [_key, [_shift, _ctrl, _alt]];
private _fnc_bound = {
    params ["_action"];
    private _bind = [TACBFT_CATEGORY, _action] call CBA_fnc_getKeybind;
    !isNil "_bind" && {_pressed in (_bind param [8, [], [[]]])}
};

if ([QEGVAR(tacpad_apps,ticKey)] call _fnc_bound && {!isNil QEFUNC(tacpad_apps,ticSend)}) exitWith {
    [true] call EFUNC(tacpad_apps,ticSend);
    true
};
private _focus = focusedCtrl _display;
if (!isNull _focus && {ctrlType _focus isEqualTo CT_EDIT}) exitWith {false};
// THE DEVICE KEYS, the battle management system's own binds (FUNC(fkey)).
private _fkey = FKEY_BINDS findIf {[format ["%1_%2", QEGVAR(devices,button), _x # 0]] call _fnc_bound};
if (_fkey >= 0) exitWith {[(FKEY_BINDS # _fkey) # 1, _display] call FUNC(fkey)};
// SELECT NET 1-8 and MUTE NET 1-8 on the full screen too (the dialog has the
// keyboard): the player's own binds; mute first, as it is select with Shift.
private _handled = false;
for "_n" from 1 to NET_KEYS do {
    if ([format ["%1_%2", QEGVAR(devices,netMute), _n]] call _fnc_bound && {!isNil QEFUNC(devices,netMute)}) exitWith {
        _handled = [_n] call EFUNC(devices,netMute);
    };
    if ([format ["%1_%2", QEGVAR(devices,netSelect), _n]] call _fnc_bound && {!isNil QEFUNC(devices,netSelect)}) exitWith {
        _handled = [_n, true] call EFUNC(devices,netSelect);
    };
};
if (_handled) exitWith {true};
if ([QGVAR(openKey)] call _fnc_bound || {[QEGVAR(devices,tabletKey)] call _fnc_bound}) exitWith {
    _display closeDisplay 0;
    true
};
false
