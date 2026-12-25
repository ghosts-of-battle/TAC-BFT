#include "script_component.hpp"
/*
 * Author: YonV
 * The LAYERS pane: every row under its heading (FUNC(layerGroups)), each with
 * its note in dim to the right of the name and ON or OFF, for the device that
 * is open. A press flips it (FUNC(setLayer)),
 * which raises QGVAR(layersChanged) and the host draws the pane again.
 * On a list host (HOST_LIST: the ATAK) the pane is FUNC(layersList)'s: a
 * phone's list of tick rows under folding headers.
 *
 * Arguments:
 * 0: Body to draw in <CONTROL>
 * 1: Width <NUMBER>
 * 2: Height <NUMBER>
 *
 * Return Value:
 * Height used <NUMBER>
 *
 * Example:
 * [_body, _w, _h] call tacbft_bft_fnc_layersPanel
 *
 * Public: Yes
 */

params [["_body", controlNull, [controlNull]], ["_w", 0, [0]], ["_h", 0, [0]]];

if (isNull _body || _w <= 0) exitWith {0};
// A list host's own layout (the ATAK's narrow pane).
if (HOST_LIST) exitWith {_this call FUNC(layersList)};
private _ink = ["ink"] call EFUNC(tacpad,theme);
private _dim = ["dim"] call EFUNC(tacpad,theme);
private _accent = ["accent"] call EFUNC(tacpad,theme);
private _ground = +(["ground"] call EFUNC(tacpad,theme));
_ground set [3, 1];
private _rowH = LAYERS_ROW_K * _w * pixelH / pixelW;
private _gapX = LAYERS_GAP_K * _w;
private _onW = LAYERS_ON_K * _w;
private _indent = LAYERS_INDENT_K * _w;
private _class = [] call FUNC(viewClass);
private _rowY = 0;

{
    _x params ["_title", "_layers"];
    [_body, [_gapX, _rowY, _w - 2 * _gapX, _rowH], _title, _dim, TEXT_LABEL, true, "left", true] call EFUNC(tacpad,drawText);
    _rowY = _rowY + _rowH;
    {
        _x params ["_layer", "_label", ["_note", "", [""]]];
        private _on = ([_class, _layer] call FUNC(layerShow)) isNotEqualTo SHOW_NO;
        private _name = [_gapX + _indent, _rowY, _w - _onW - _indent - 3 * _gapX, _rowH];
        private _cell = [_w - _onW - _gapX, _rowY + _rowH * LAYERS_CELL_INSET, _onW, _rowH * (1 - 2 * LAYERS_CELL_INSET)];
        [_body, _name, _label, [_dim, _ink] select _on, LAYERS_TEXT] call EFUNC(tacpad,drawText);
        if (_note isNotEqualTo "") then {
            [_body, _name, _note, _dim, LAYERS_TEXT, false, "right"] call EFUNC(tacpad,drawText);
        };
        if (_on) then {
            [_body, _cell, _accent] call EFUNC(tacpad,drawFill);
            [_body, _cell, "ON", _ground, TEXT_LABEL, true, "center", true] call EFUNC(tacpad,drawText);
        } else {
            [_body, _cell, _dim, RULE_THIN] call EFUNC(tacpad,drawFrame);
            [_body, _cell, "OFF", _dim, TEXT_LABEL, true, "center", true] call EFUNC(tacpad,drawText);
        };
        private _hit = [_body, [0, _rowY, _w, _rowH], {
            params ["_ctrl"];
            (_ctrl getVariable [QGVAR(data), []]) call FUNC(setLayer);
        }] call EFUNC(tacpad,drawHit);
        _hit setVariable [QGVAR(data), [_class, _layer, !_on]];
        _rowY = _rowY + _rowH;
    } forEach _layers;
    _rowY = _rowY + _rowH * LAYERS_CELL_INSET;
} forEach ([] call FUNC(layerGroups));
_rowY
