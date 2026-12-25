#include "script_component.hpp"
/*
 * Author: YonV
 * The player's own message box, in the middle of the overlay screen: MESSAGE
 * THE ADMINS and CLOSE over the box (FUNC(messages)).
 *
 * Arguments:
 * 0: The overlay screen <DISPLAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_display] call tacbft_app_adminpanel_fnc_msgBox
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]]];

if (isNull _display) exitWith {};
{ctrlDelete _x} forEach (uiNamespace getVariable [QGVAR(groups), []]);
uiNamespace setVariable [QGVAR(groups), []];

private _w = safeZoneW * OVERLAY_MSG_W;
private _h = safeZoneH * OVERLAY_MSG_H;
private _pane = [_display, [safeZoneX + (safeZoneW - _w) / 2, safeZoneY + (safeZoneH - _h) / 2, _w, _h]] call FUNC(pane);
private _pad = PAD * HOST_W;
private _gy = PAD * HOST_H;
private _rowH = ROW_H_SCREEN * ROW_K;
private _iw = _w - 2 * _pad;

[_pane, [_pad, _gy, _iw * 0.7, _rowH], "MESSAGE THE ADMINS", ["ink"] call EFUNC(tacpad,theme), TEXT_TITLE, true] call EFUNC(tacpad,drawText);
[_pane, [_pad + _iw * 0.75, _gy, _iw * 0.25, _rowH], "CLOSE", {
    (uiNamespace getVariable [QGVAR(overlay), displayNull]) closeDisplay 2;
}] call FUNC(button);
private _top = 3 * _gy + _rowH;
private _body = [_pane, [_pad, _top, _iw, _h - _top - _gy]] call FUNC(body);
[_body, _iw - ([] call EFUNC(tacpad,scrollW)), _rowH, false] call FUNC(messages);
