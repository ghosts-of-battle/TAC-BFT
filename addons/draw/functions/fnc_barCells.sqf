#include "script_component.hpp"
/*
 * Author: YonV
 * A row (or grid) of the bar's cells, as the MARK card draws them: the picked
 * one filled in the ink, the rest outlined; a swatch fills its cell; an icon
 * sits square in it. A press picks the cell's value (FUNC(barSet)). On a list
 * host (HOST_LIST) the picked one is outlined, not filled, and an icon with a
 * name has the icon at the left and the name beside it.
 *
 * Arguments:
 * 0: Body <CONTROL>
 * 1: Rectangle [x, y, w, cell height] <ARRAY>
 * 2: Cells [[label, icon, swatch RGBA or [], value, tooltip, own colours (true:
 *    the icon's own; an RGBA: icon and label in it),
 *    its own key ("" for the row's), on (a toggle's; -1 for value = picked)], ...] <ARRAY>
 * 3: The picked value <ANY>
 * 4: State key the press sets <STRING>
 * 5: Columns <NUMBER>
 * 6: Icon cells - the icon on top, the label under it, as the mockup's MAP
 *    TOOLS and DRAW rows; a swatch's label is drawn over its colour <BOOL>
 *    (optional, default false)
 * 7: Gap between cells, x and y <ARRAY> (optional, default [PAD, PAD])
 *
 * Return Value:
 * Rows drawn <NUMBER>
 *
 * Example:
 * [_body, [_x, _y, _w, _rowH], _cells, _state get "tool", "tool", 5] call tacbft_draw_fnc_barCells
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_rect", [], [[]], 4], ["_cells", [], [[]]], "_picked", ["_key", "", [""]], ["_cols", 1, [0]], ["_stacked", false, [false]], ["_gap", [], [[]]]];

if (isNull _body || {_cells isEqualTo []}) exitWith {0};
_rect params ["_rx", "_ry", "_rw", "_cellH"];
([] call EFUNC(tacpad,theme)) params ["_ground", "_ink", "", "_line"];
private _solid = [_ground # 0, _ground # 1, _ground # 2, 1];
private _pad = _gap param [0, PAD * HOST_W];
private _padY = _gap param [1, PAD * HOST_H];
private _cellW = _rw / (_cols max 1);
private _list = HOST_LIST;
{
    _x params ["_label", ["_icon", ""], ["_swatch", []], "_value", ["_tip", ""], ["_own", false], ["_cellKey", ""], ["_forceOn", -1]];
    private _on = [_value isEqualTo _picked, _forceOn] select (_forceOn isEqualType true);
    private _cell = [_rx + (_forEachIndex mod _cols) * _cellW, _ry + floor (_forEachIndex / _cols) * _cellH, _cellW - _pad, _cellH - _padY];
    _cell params ["_cx", "_cy", "_cw", "_ch"];
    if (_swatch isNotEqualTo []) then {
        private _inset = [[_pad, _padY], [0, 0]] select (_label isNotEqualTo "");
        _inset params ["_ix", "_iy"];
        [_body, [_cx + _ix, _cy + _iy, _cw - 2 * _ix, _ch - 2 * _iy], _swatch] call EFUNC(tacpad,drawFill);
        [_body, _cell, [_line, _ink] select _on, [RULE_THIN, RULE_THICK] select _on] call EFUNC(tacpad,drawFrame);
    } else {
        switch (true) do {
            // A list host outlines the picked cell (layout A), never fills it.
            case (_list): {[_body, _cell, [_line, _ink] select _on, [RULE_THIN, RULE_THICK] select _on] call EFUNC(tacpad,drawFrame)};
            case (_on): {[_body, _cell, _ink] call EFUNC(tacpad,drawFill)};
            default {[_body, _cell, _line, RULE_THIN] call EFUNC(tacpad,drawFrame)};
        };
    };
    private _glyph = [_ink, _solid] select (_on && !_list);
    // A labelled swatch (BLUFOR, OPFOR ...): dark text on its colour.
    if (_swatch isNotEqualTo []) then {_glyph = [0, 0, 0, 1]};
    // A cell may carry its own colour for icon and label (CLEAR).
    if (_own isEqualType [] && {count _own isEqualTo 4} && {!_on}) then {_glyph = _own};
    private _ownTint = _own isEqualTo true;
    if (_stacked) then {
        private _ih = _ch * BAR_ICON_K * BAR_K_ICON_TOP;
        private _iw = _ih * pixelW / pixelH;
        if (_icon isNotEqualTo "") then {
            [_body, [_cx + (_cw - _iw) / 2, _cy + (_ch * BAR_K_ICON_TOP - _ih) / 2 + _padY, _ih], _icon, [_glyph, []] select _ownTint] call EFUNC(tacpad,drawIcon);
        };
        if (_label isNotEqualTo "") then {
            [_body, [_cx, _cy + _ch * BAR_K_ICON_TOP, _cw, _ch * (1 - BAR_K_ICON_TOP)], _label, _glyph, TEXT_LABEL, false, "center", false, "", true] call EFUNC(tacpad,drawText);
        };
    } else {
        // A list host's icon row: the icon at the left, its name beside it.
        if (_list && _icon isNotEqualTo "" && _label isNotEqualTo "") then {
            private _ih = _ch * BAR_ICON_K;
            private _iw = _ih * pixelW / pixelH;
            private _inset = (_ch - _ih) / 2;
            [_body, [_cx + _pad, _cy + _inset, _ih], _icon, [_glyph, []] select _ownTint] call EFUNC(tacpad,drawIcon);
            [_body, [_cx + 2 * _pad + _iw, _cy, _cw - 3 * _pad - _iw, _ch], _label, _glyph, TEXT_LABEL, _on, "left", false, "", false] call EFUNC(tacpad,drawText);
            _icon = "";
            _label = "";
        };
        if (_icon isNotEqualTo "") then {
            private _ih = _ch * BAR_ICON_K;
            private _iw = _ih * pixelW / pixelH;
            [_body, [_cx + (_cw - _iw) / 2, _cy + (_ch - _ih) / 2, _ih], _icon, [_glyph, []] select _ownTint] call EFUNC(tacpad,drawIcon);
        };
        if (_label isNotEqualTo "") then {
            [_body, _cell, _label, _glyph, TEXT_LABEL, _on, "center", false, "", true] call EFUNC(tacpad,drawText);
        };
    };
    private _hit = [_body, _cell, {
        params ["_ctrl"];
        [_ctrl getVariable [QGVAR(key), ""], _ctrl getVariable QGVAR(value)] call FUNC(barSet);
    }] call EFUNC(tacpad,drawHit);
    _hit setVariable [QGVAR(key), [_key, _cellKey] select (_cellKey isNotEqualTo "")];
    _hit setVariable [QGVAR(value), _value];
    if (_tip isNotEqualTo "") then {_hit ctrlSetTooltip _tip};
} forEach _cells;
ceil (count _cells / (_cols max 1))
