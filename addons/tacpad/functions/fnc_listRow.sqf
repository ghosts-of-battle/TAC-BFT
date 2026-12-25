#include "script_component.hpp"
/*
 * Author: YonV
 * One compact row of a list host's pane (HOST_LIST: the ATAK; user,
 * 2026-12-24: "It is not space conscious ... It's just not usable"): a phone
 * list's row - an icon at the left, its word beside it, a short word and a
 * tick box at the right, a thin rule under it. The picked row has a bar of
 * the accent down its left edge and its word in bold. Not live: dim, and a
 * press does nothing.
 *
 * Arguments:
 * 0: Body <CONTROL>
 * 1: Rectangle [x, y, w, h] <ARRAY>
 * 2: Word <STRING>
 * 3: Picked <BOOL>
 * 4: What a press does, given [the row's button]; its value is LIST_ROW_VALUE <CODE>
 * 5: Value <ANY> (optional, default "")
 * 6: Icon <STRING> (optional, default "": none)
 * 7: Icon's colour RGBA, [] for its own <ARRAY> (optional, default: the word's)
 * 8: The short word at the right <STRING> (optional, default "")
 * 9: Tick box: -1 none, 0 empty, 1 ticked <NUMBER> (optional, default -1)
 * 10: Live <BOOL> (optional, default true)
 *
 * Return Value:
 * The row's button, controlNull when not live <CONTROL>
 *
 * Example:
 * [_body, [0, _y, _w, LIST_ROW_ONE], "FRIENDLY", false, {}, "friendly", "", [], "", 1] call tacbft_tacpad_fnc_listRow
 *
 * Public: Yes
 */

params [
    ["_body", controlNull, [controlNull]], ["_rect", [], [[]], 4], ["_word", "", [""]], ["_on", false, [false]],
    ["_code", {}, [{}]], ["_value", ""], ["_icon", "", [""]], "_iconColour", ["_right", "", [""]],
    ["_tick", -1, [0]], ["_live", true, [false]]
];

if (isNull _body) exitWith {controlNull};
_rect params ["_rx", "_ry", "_rw", "_rh"];
private _ink = ["ink"] call FUNC(theme);
private _dim = ["dim"] call FUNC(theme);
private _accent = ["accent"] call FUNC(theme);
private _colour = [_dim, _ink] select _live;
private _padX = LIST_PAD_X;
private _x0 = _rx + _padX;

// The picked row's bar down its left edge.
if (_on) then {
    [_body, [_rx, _ry, LIST_MARK_PX * pixelW, _rh], _accent] call FUNC(drawFill);
};
if (_icon isNotEqualTo "") then {
    private _iconH = LIST_ICON_K * _rh;
    if (isNil "_iconColour") then {_iconColour = _colour};
    [_body, [_x0, _ry + (_rh - _iconH) / 2, _iconH], _icon, _iconColour] call FUNC(drawIcon);
    _x0 = _x0 + _iconH * pixelW / pixelH + _padX;
};
// The tick box at the right, the short word before it.
private _x1 = _rx + _rw - _padX;
if (_tick >= 0) then {
    private _boxH = LIST_TICK_K * _rh;
    private _boxW = _boxH * pixelW / pixelH;
    private _box = [_x1 - _boxW, _ry + (_rh - _boxH) / 2, _boxW, _boxH];
    if (_tick > 0) then {[_body, _box, _accent] call FUNC(drawFill)};
    [_body, _box, _colour, [RULE_THIN, RULE_THICK] select (_tick > 0)] call FUNC(drawFrame);
    _x1 = _x1 - _boxW - _padX;
};
if (_right isNotEqualTo "") then {
    private _rightW = (_right getTextWidth [FONT_LABEL, [] call FUNC(fontH)]) + _padX;
    [_body, [_x1 - _rightW, _ry, _rightW, _rh], _right, [_dim, _ink] select _on, TEXT_BODY, false, "right", false, "", false] call FUNC(drawText);
    _x1 = _x1 - _rightW - _padX;
};
[_body, [_x0, _ry, (_x1 - _x0) max 0, _rh], _word, _colour, TEXT_BODY, _on, "left", false, "", false] call FUNC(drawText);
[_body, [_rx, _ry + _rh - RULE_THIN * pixelH, _rw, RULE_THIN * pixelH], ["line"] call FUNC(theme)] call FUNC(drawFill);

if (!_live) exitWith {controlNull};
private _hit = [_body, _rect, _code] call FUNC(drawHit);
_hit setVariable [LIST_ROW_VALUE, _value];
_hit
