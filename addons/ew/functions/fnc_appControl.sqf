#include "script_component.hpp"
/*
 * Author: YonV
 * The EW app's CONTROL tab - his jammer, laid out as the MCS EW / JAMMER
 * CONTROL screen (user, 2026-11-27) in the tacpad's own theme and chrome:
 *
 *   TRANSMITTER  the power switch ring and the state word under it, what it
 *                is doing, then the coverage dial and the power system
 *                (FUNC(appControlTx))
 *   SETTINGS     one row per setting - segmented controls and steppers
 *                (FUNC(appControlSettings))
 *   the strip    decoys, how jammed he is here, the side's other jammers
 *                (FUNC(appControlStrip))
 *
 * Every value is his slice (FUNC(publish), read through FUNC(jamView)); every
 * press is the change FUNC(jamSet) has always taken, checked by the server
 * and answered in his next slice. Spot, spoof and targeted stay ISR's.
 *
 * Also drawn by the JAMMING app (tacbft_tacpad_apps), on its own frame.
 *
 * Arguments:
 * 0: App body <CONTROL>
 * 1: Top y <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_body, 0.05] call tacbft_ew_fnc_appControl
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_top", 0, [0]]];

if (isNull _body) exitWith {};

private _rowH = ROW_H * EGVAR(tacpad,textScale) * EGVAR(tacpad,uiScale) * HOST_H;
(ctrlPosition _body) params ["", "", "_w", "_h"];
private _pad = PAD * HOST_W;
private _padY = PAD * HOST_H;

private _view = [] call FUNC(jamView);

private _stripH = _rowH * CONTROL_STRIP_ROWS;
private _panelH = (_h - _top - _padY * PANEL_GAP_PADS - _stripH - _padY) max 0;
private _leftW = (_w - 2 * _pad) * CONTROL_LEFT_W;
private _rightX = _pad + _leftW + _pad * PANEL_GAP_PADS;
private _rightW = _w - _pad - _rightX;

private _tx = [_body, [_pad, _top, _leftW, _panelH], "TRANSMITTER", _view get "devId"] call EFUNC(tacpad_apps,appPagePanel);
[_body, _tx, _view] call FUNC(appControlTx);

private _note = ["SPOT, SPOOF, TARGETED: ISR ONLY", "ISR OPERATOR"] select (_view get "isr");
private _settings = [_body, [_rightX, _top, _rightW, _panelH], "SETTINGS", _note] call EFUNC(tacpad_apps,appPagePanel);
[_body, _settings, _view] call FUNC(appControlSettings);

[_body, [_pad, _top + _panelH + _padY * PANEL_GAP_PADS, _w - 2 * _pad, _stripH], _view] call FUNC(appControlStrip);
