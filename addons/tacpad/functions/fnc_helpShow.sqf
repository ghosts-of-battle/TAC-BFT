#include "script_component.hpp"
/*
 * Author: YonV
 * Shows one line of help text by the mouse (user, 2026-12-24: "if you mouse
 * over a button for 2 seconds, I want it to pop up helper text"). One help
 * line per display, reused; FUNC(helpHide) takes it down.
 *
 * Arguments:
 * 0: Display <DISPLAY>
 * 1: Text <STRING>
 * 2: Top left [x, y], [] by the mouse <ARRAY> (optional, default [])
 *
 * Return Value:
 * None
 *
 * Example:
 * [_display, "Route to here."] call tacbft_tacpad_fnc_helpShow
 *
 * Public: Yes
 */

params [["_display", displayNull, [displayNull]], ["_text", "", [""]], ["_at", [], [[]]]];

if (isNull _display || _text isEqualTo "") exitWith {};
private _ctrl = _display getVariable [QGVAR(help), controlNull];
if (isNull _ctrl) then {
    _ctrl = _display ctrlCreate ["RscStructuredText", -1];
    _display setVariable [QGVAR(help), _ctrl];
};
private _lineH = [TEXT_BODY] call FUNC(textH);
private _fontH = _lineH / TEXT_LEADING;
private _padX = HELP_PAD_PX * pixelW;
// AS WIDE AS ITS WORDS, the engine's extra width and the control's margins in
// (user, 2026-12-24: "there's some wrap text, so I don't know what it's
// saying" - measured bare, the last word wrapped out of its one-line box).
// Wider than HELP_MAX_W of the screen, it wraps, and the box is as many lines
// high as it takes.
private _need = (_text getTextWidth [FONT_LABEL, _fontH]) * TEXT_WIDTH_SLACK / TEXT_FIT_SPARE + TEXT_SIDES + 2 * _padX;
private _w = _need min (safeZoneW * HELP_MAX_W);
private _h = _lineH * ceil (_need / _w);
if (_at isEqualTo []) then {
    getMousePosition params ["_mx", "_my"];
    _at = [_mx + HELP_OFFSET_PX * pixelW, _my + HELP_OFFSET_PX * pixelH];
};
private _x = (_at # 0) min (safeZoneX + safeZoneW - _w);
private _y = (_at # 1) min (safeZoneY + safeZoneH - _h);
_ctrl ctrlSetPosition [_x, _y, _w, _h];
_ctrl ctrlSetBackgroundColor HELP_GROUND;
_ctrl ctrlSetFontHeight _fontH;
_ctrl ctrlSetStructuredText parseText format ["<t font='%1' color='%2'>%3</t>", FONT_LABEL, HELP_INK call BIS_fnc_colorRGBAtoHTML, [_text] call FUNC(xmlSafe)];
_ctrl ctrlShow true;
_ctrl ctrlCommit 0;
