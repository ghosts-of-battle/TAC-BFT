#include "script_component.hpp"
/*
 * Author: YonV
 * The layer drop-down of DRAW ON LAYER and DROP MARK (user, 2026-12-20: "needs
 * to match the map layers drop down"): the layer picked, its note and an arrow;
 * pressed, the list opens under it with every layer of FUNC(layerChoices).
 * One not usable is dim and does nothing. A pick closes the list.
 *
 * Arguments:
 * 0: Body <CONTROL>
 * 1: [x, y, w, row height] <ARRAY>
 * 2: The channel picked <STRING>
 * 3: What a pick does, given [channel id] <CODE>
 * 4: The uiNamespace variable that keeps it open <STRING>
 * 5: The notes beside the names - false for a narrow drop-down <BOOL> (optional, default true)
 *
 * Return Value:
 * Height used <NUMBER>
 *
 * Example:
 * [_body, [_x, _y, _w, _rowH], "squad", {}, "tacbft_draw_quickLayerOpen"] call tacbft_draw_fnc_layerPick
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_rect", [], [[]], 4], ["_picked", "", [""]], ["_code", {}, [{}]], ["_openVar", "", [""]], ["_notes", true, [false]]];

_rect params ["_x0", "_y0", "_w", "_rowH"];
([] call EFUNC(tacpad,theme)) params ["_ground", "_ink"];
private _dim = ["dim"] call EFUNC(tacpad,theme);
private _solid = [_ground # 0, _ground # 1, _ground # 2, 1];
private _pad = PAD * HOST_W;
private _open = uiNamespace getVariable [_openVar, false];
private _choices = [] call FUNC(layerChoices);
private _at = _choices findIf {(_x # 0) isEqualTo _picked};
(_choices param [_at, [_picked, toUpper _picked, "", false]]) params ["", "_name", "_note"];

// The head: what is picked, its note, the arrow.
private _arrowH = LAYER_PICK_ARROW_K * _rowH;
private _arrowW = _arrowH * pixelW / pixelH;
private _textW = _w - 3 * _pad - _arrowW;
[_body, [_x0, _y0, _w, _rowH], _solid] call EFUNC(tacpad,drawFill);
[_body, [_x0, _y0, _w, _rowH], _ink, RULE_THICK] call EFUNC(tacpad,drawFrame);
[_body, [_x0 + _pad, _y0, _textW, _rowH], _name, _ink, QUICK_TEXT, true] call EFUNC(tacpad,drawText);
if (_notes) then {[_body, [_x0 + _pad, _y0, _textW, _rowH], _note, _dim, QUICK_TEXT, false, "right"] call EFUNC(tacpad,drawText)};
[_body, [_x0 + _w - _pad - _arrowW, _y0 + (_rowH - _arrowH) / 2, _arrowH], [LAYER_PICK_ARROW, LAYER_PICK_ARROW_OPEN] select _open, _ink] call EFUNC(tacpad,drawIcon);
private _head = [_body, [_x0, _y0, _w, _rowH], {
    params ["_ctrl"];
    private _var = _ctrl getVariable [QGVAR(quick), ""];
    uiNamespace setVariable [_var, !(uiNamespace getVariable [_var, false])];
    [] call FUNC(barRedraw);
}] call EFUNC(tacpad,drawHit);
_head setVariable [QGVAR(quick), _openVar];
if (!_open) exitWith {_rowH};

// The list: every layer, the picked one lit.
private _rowY = _y0 + _rowH;
{
    _x params ["_id", "_rowName", "_rowNote", "_usable"];
    private _lit = _id isEqualTo _picked;
    private _text = [[_dim, _ink] select _usable, _solid] select _lit;
    [_body, [_x0, _rowY, _w, _rowH], [_solid, _ink] select _lit] call EFUNC(tacpad,drawFill);
    [_body, [_x0, _rowY, _w, _rowH], _dim, RULE_THIN] call EFUNC(tacpad,drawFrame);
    [_body, [_x0 + _pad, _rowY, _textW, _rowH], _rowName, _text, QUICK_TEXT, _lit] call EFUNC(tacpad,drawText);
    if (_notes) then {[_body, [_x0 + _pad, _rowY, _textW, _rowH], _rowNote, [_dim, _solid] select _lit, QUICK_TEXT, false, "right"] call EFUNC(tacpad,drawText)};
    if (_usable) then {
        private _hit = [_body, [_x0, _rowY, _w, _rowH], {
            params ["_ctrl"];
            (_ctrl getVariable [QGVAR(quick), []]) params ["_var", "_pick", "_then"];
            uiNamespace setVariable [_var, false];
            [_pick] call _then;
            [] call FUNC(barRedraw);
        }] call EFUNC(tacpad,drawHit);
        _hit setVariable [QGVAR(quick), [_openVar, _id, _code]];
    };
    _rowY = _rowY + _rowH;
} forEach _choices;
_rowY - _y0
