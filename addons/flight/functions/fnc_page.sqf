#include "script_component.hpp"
/*
 * Author: YonV
 * Opens a flight app's page: the frame, and what every one of them starts with,
 * the aircraft's call sign and type. Outside an aircraft it says so, and there is
 * no page to draw.
 *
 * Arguments:
 * 0: The host display <DISPLAY>
 * 1: Title <STRING>
 *
 * Return Value:
 * 0: The body to draw in, controlNull for nothing to draw <CONTROL>
 * 1: The aircraft <OBJECT>
 * 2: Left edge, top and width left <ARRAY>
 * 3: Where the page ends <NUMBER>
 *
 * Example:
 * ([_display, "STATE"] call tacbft_flight_fnc_page) params ["_body", "_vehicle", "_area", "_bottom"]
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]], ["_title", "", [""]]];

([_display, _title] call EFUNC(tacpad,appFrame)) params ["", "_body"];
if (isNull _body) exitWith {[controlNull, objNull, [0, 0, 0], 0]};

([] call EFUNC(tacpad,theme)) params ["", "_ink"];
private _muted = ["muted"] call EFUNC(tacpad,theme);
(ctrlPosition _body) params ["", "", "_w", "_h"];
private _pad = PAD * HOST_W;
private _padY = PAD * HOST_H;
private _vehicle = [] call FUNC(aircraft);
private _in = _w - 2 * _pad;
if (isNull _vehicle) exitWith {
    [_body, [_pad, _padY, _in, KV_ROW_H], "YOU ARE IN NO AIRCRAFT", _muted, KV_TEXT] call EFUNC(tacpad,drawText);
    [controlNull, objNull, [0, 0, 0], 0]
};

([_vehicle] call FUNC(name)) params ["_callsign", "_type"];
[_body, [_pad, _padY, _in, KV_ROW_H], _callsign, _ink, KV_TEXT, true] call EFUNC(tacpad,drawText);
if (_type isNotEqualTo _callsign) then {
    [_body, [_pad + _in * HALF, _padY, _in * HALF, KV_ROW_H], _type, _muted, KV_TEXT, false, "right"] call EFUNC(tacpad,drawText);
};
private _y = _padY + KV_ROW_H;
[_body, [_pad, _y, _in, RULE_THIN * pixelH], _ink] call EFUNC(tacpad,drawFill);
[_body, _vehicle, [_pad, _y + _padY, _in], _h - _padY]
