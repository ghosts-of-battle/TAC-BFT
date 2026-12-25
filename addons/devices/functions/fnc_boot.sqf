#include "script_component.hpp"
/*
 * Author: YonV
 * THE BOOT SCREEN (docs/new/DESIGN_OS.md section 9): over a device's screen,
 * ghostOS with the ghost logo and Linux-like boot text, then a TAC//BFT
 * starting screen with a bar, then gone. Decoration only (O14).
 *
 * ONCE PER LIFE PER DEVICE (O43): the first time a device's screen shows -
 * the tablet opened, the walking view up - and again after a respawn
 * (GVAR(booted) is emptied when the player's unit changes, XEH_postInit).
 * Fixed length per device (BOOT_SECONDS), the same text on every device. No
 * key skips it: the device keys do nothing until it ends (GVAR(bootUntil),
 * FUNC(softKey), FUNC(overlayButton)).
 *
 * Arguments:
 * 0: The device's display <DISPLAY>
 * 1: Frame class in CfgTacbftDevices <STRING>
 * 2: Screen position [x, y, w, h] <ARRAY>
 *
 * Return Value:
 * Booting now <BOOL>
 *
 * Example:
 * [_display, "large", _screenPos] call tacbft_devices_fnc_boot
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]], ["_frame", "", [""]], ["_screenPos", [], [[]], 4]];
if (isNull _display || {_frame in GVAR(booted)}) exitWith {false};
GVAR(booted) pushBack _frame;

private _seconds = (createHashMapFromArray BOOT_SECONDS) getOrDefault [_frame, BOOT_SECONDS_DEFAULT];
GVAR(bootUntil) = GVAR(bootUntil) max (CBA_missionTime + _seconds);

private _class = [_frame] call FUNC(deviceClass);
((createHashMapFromArray HINT_DESIGN) getOrDefault [_class, [TABLET_DESIGN_W, TABLET_DESIGN_H]]) params ["", "_designH"];
_screenPos params ["_sx", "_sy", "_sw", "_sh"];
private _lineH = BOOT_LINE_U * _sh / _designH;
private _pad = _lineH / 2;

private _ground = _display ctrlCreate ["RscText", -1];
_ground ctrlSetPosition _screenPos;
_ground ctrlSetBackgroundColor BOOT_GROUND;

// The logo, square on screen, top centre.
private _logoH = _sh * BOOT_LOGO_K;
private _logoW = _logoH * pixelW / pixelH;
private _logo = _display ctrlCreate ["RscPicture", -1];
_logo ctrlSetPosition [_sx + (_sw - _logoW) / 2, _sy + _pad, _logoW, _logoH];
_logo ctrlSetText BOOT_LOGO;

// The boot text under it, left aligned, monospace.
private _textY = _sy + _pad * 2 + _logoH;
private _text = _display ctrlCreate ["RscStructuredText", -1];
_text ctrlSetPosition [_sx + _pad, _textY, _sw - 2 * _pad, _sy + _sh - _textY - _pad];
_text ctrlSetFontHeight (_lineH * BOOT_TEXT_K);

// The TAC//BFT screen: the title, STARTING and a bar, centred (structured
// text: the engine has no command to centre an RscText made at runtime).
private _fnc_centred = {
    params ["_rect", "_font", "_size", "_colour", "_words"];
    private _ctrl = _display ctrlCreate ["RscStructuredText", -1];
    _ctrl ctrlSetPosition _rect;
    _ctrl ctrlSetFontHeight _size;
    _ctrl ctrlSetStructuredText parseText format ["<t align='center' font='%1' color='%2'>%3</t>", _font, _colour call BIS_fnc_colorRGBAtoHTML, _words];
    _ctrl
};
private _title = [[_sx, _sy + _sh / 2 - _lineH * BOOT_TITLE_K, _sw, _lineH * BOOT_TITLE_K], FONT_MONO_BOLD, _lineH * BOOT_TITLE_K * BOOT_TITLE_TEXT_K, BOOT_INK, BOOT_TITLE] call _fnc_centred;
private _starting = [[_sx, _sy + _sh / 2, _sw, _lineH], FONT_MONO, _lineH * BOOT_TEXT_K, BOOT_DIM, BOOT_STARTING] call _fnc_centred;
private _barH = BOOT_BAR_U * _sh / _designH;
private _barRect = [_sx + _sw * (1 - BOOT_BAR_W_K) / 2, _sy + _sh / 2 + _lineH * BOOT_BAR_GAP_K, _sw * BOOT_BAR_W_K, _barH];
private _barBack = _display ctrlCreate ["RscText", -1];
_barBack ctrlSetPosition _barRect;
_barBack ctrlSetBackgroundColor BOOT_BAR_BACK;
private _bar = _display ctrlCreate ["RscText", -1];
_bar ctrlSetPosition [_barRect # 0, _barRect # 1, 0, _barH];
_bar ctrlSetBackgroundColor BOOT_BAR_COLOUR;

private _ctrls = [_ground, _logo, _text, _title, _starting, _barBack, _bar];
{
    _x ctrlCommit 0;
} forEach _ctrls;
{_x ctrlShow false} forEach [_title, _starting, _barBack, _bar];

[{
    params ["_args", "_handle"];
    _args params ["_display", "_ctrls", "_start", "_seconds", "_barW"];
    _ctrls params ["_ground", "_logo", "_text", "_title", "_starting", "_barBack", "_bar"];
    private _t = (CBA_missionTime - _start) / _seconds;
    if (isNull _display || _t >= 1) exitWith {
        [_handle] call CBA_fnc_removePerFrameHandler;
        {ctrlDelete _x} forEach _ctrls;
        // Booted: no modifier is taken as held from before. A Ctrl from the
        // opening (ACE's self menu) whose KeyUp was never seen showed the
        // radio channels on F1-F5 until a key was touched (user, 2026-12-24);
        // a modifier really held comes back with its next key event.
        if (true in GVAR(modsHeld)) then {
            GVAR(modsHeld) = [false, false, false];
            private _tablet = uiNamespace getVariable [QGVAR(display), displayNull];
            if (!isNull _tablet) then {[_tablet, [true] call FUNC(hintWords)] call FUNC(hintDraw)};
        };
    };
    if (_t < BOOT_OS_SHARE) then {
        private _lines = BOOT_LINES;
        private _shown = ceil (count _lines * (_t / BOOT_OS_SHARE)) max 1;
        _text ctrlSetStructuredText parseText format ["<t font='%1'>%2</t>", FONT_MONO, (_lines select [0, _shown]) joinString "<br/>"];
    } else {
        {_x ctrlShow false} forEach [_logo, _text];
        {_x ctrlShow true} forEach [_title, _starting, _barBack, _bar];
        (ctrlPosition _bar) params ["_bx", "_by", "", "_bh"];
        _bar ctrlSetPosition [_bx, _by, _barW * ((_t - BOOT_OS_SHARE) / (1 - BOOT_OS_SHARE)) min _barW, _bh];
        _bar ctrlCommit 0;
    };
}, BOOT_TICK, [_display, _ctrls, CBA_missionTime, _seconds, _barRect # 2]] call CBA_fnc_addPerFrameHandler;
true
