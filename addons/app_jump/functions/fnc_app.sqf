#include "script_component.hpp"
/*
 * Author: YonV
 * JUMP: the aircraft's light and the three presses that move it (user,
 * 2026-12-24: "a red light, green light app"; "a 30-second warning or
 * 60-second warning, whatever they decide. And green is to go").
 *
 *   LIGHT   RED
 *   [ RED 60 ] [ RED 30 ]
 *   [       GREEN       ]
 *
 * RED 60 / RED 30 turn the light red and warn everyone aboard; GREEN turns it
 * green and sends GO (FUNC(press), FUNC(srvLight)). No light in the aircraft:
 * the page and the popups only. The state is the
 * aircraft's, so every crewman and leader sees the same; the page is drawn
 * again when it changes (FUNC(watch)).
 *
 * Arguments:
 * 0: Map display <DISPLAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_display] call tacbft_app_jump_fnc_app
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]]];

if (isNull _display) exitWith {};

([_display, APP_TITLE, APP_W, APP_H] call EFUNC(tacpad,appFrame)) params ["", "_body"];
if (isNull _body) exitWith {};

([] call EFUNC(tacpad,theme)) params ["_ground", "_ink"];
(ctrlPosition _body) params ["", "", "_w"];
private _padX = PAD * HOST_W;
private _padY = PAD * HOST_H;
private _lineH = [TEXT_BODY] call EFUNC(tacpad,textH);
private _keyH = _lineH * KEY_H_K;
private _innerW = _w - 2 * _padX;

private _vehicle = objectParent (call CBA_fnc_currentUnit);
private _y = _padY;
if (isNull _vehicle || {!(_vehicle isKindOf "Air")}) exitWith {
    [_body, [_padX, _y, _innerW, _lineH], WORD_NO_AIRCRAFT, _ink, TEXT_BODY, true] call EFUNC(tacpad,drawText);
};

// The light now: off grey, red the caution colour (a warning), green done.
private _light = _vehicle getVariable [QGVAR(light), LIGHT_OFF];
private _state = switch (_light) do {
    case LIGHT_RED: {[WORD_RED, RED_NOTE]};
    case LIGHT_GREEN: {[WORD_GREEN, GREEN_NOTE]};
    default {[WORD_OFF, ["dim"] call EFUNC(tacpad,theme)]};
};
[_body, [_padX, _y, _innerW / 2, _lineH], WORD_LIGHT, _ink, TEXT_BODY, true] call EFUNC(tacpad,drawText);
[_body, [_padX + _innerW / 2, _y, _innerW / 2, _lineH], _state # 0, _state # 1, TEXT_BODY, true, "right"] call EFUNC(tacpad,drawText);
_y = _y + _lineH + _padY;

// A press: its light and seconds ride on its hit.
private _fnc_key = {
    params ["_rect", "_label", "_light", "_seconds", "_fill"];
    [_body, _rect, _fill] call EFUNC(tacpad,drawFill);
    [_body, _rect, _ink, RULE_THIN] call EFUNC(tacpad,drawFrame);
    [_body, _rect, _label, [_ink, _ground] select (_fill isNotEqualTo _ground), TEXT_BODY, true, "center"] call EFUNC(tacpad,drawText);
    private _hit = [_body, _rect, {
        params ["_ctrl"];
        [_ctrl getVariable [QGVAR(light), LIGHT_RED], _ctrl getVariable [QGVAR(seconds), 0]] call FUNC(press);
    }] call EFUNC(tacpad,drawHit);
    _hit setVariable [QGVAR(light), _light];
    _hit setVariable [QGVAR(seconds), _seconds];
};

private _count = count RED_SECONDS;
private _keyW = (_innerW - (_count - 1) * _padX) / _count;
{
    [[_padX + _forEachIndex * (_keyW + _padX), _y, _keyW, _keyH], format [WORD_RED_KEY, _x], LIGHT_RED, _x, _ground] call _fnc_key;
} forEach RED_SECONDS;
_y = _y + _keyH + _padY;
[[_padX, _y, _innerW, _keyH], WORD_GREEN_KEY, LIGHT_GREEN, 0, GREEN_NOTE] call _fnc_key;
