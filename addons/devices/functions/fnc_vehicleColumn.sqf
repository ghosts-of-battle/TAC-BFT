#include "script_component.hpp"
/*
 * Author: YonV
 * Draws one column of VEHICLE STATUS from its lines (FUNC(vehicleLines)):
 * section heads with their right label and the ink rule under them (the app
 * rule of docs/DESIGN_TABLET_APPS.md), bar rows for damage and fuel, and plain
 * label / value rows, each over a thin rule.
 *
 * A COLUMN THAT RUNS OUT OF ROOM SAYS SO: the lines that do not fit above the
 * bottom it is given are counted on a last "+N MORE" row instead of running
 * off the page. FUNC(appVehicle) gives every column room for all its lines
 * since 2026-12-24 (the page scrolls), so it is the guard, not the layout.
 *
 * Colours come in as theme token names and are resolved here, through
 * tacbft_tacpad_fnc_theme, so the page repaints with the scheme.
 *
 * ONE SIZE, ONE LINE PER ROW (user, 2026-12-24: overlapping text): every
 * line is drawn at the one text size and never set smaller; a line too long
 * for its cell is cut to fit, and a head's right label and a row's label have
 * only what the words beside them leave.
 *
 * A VALUE'S TONE IS A FILL, NEVER ITS TEXT. The swatches (TONE_OK, TONE_WARN)
 * are too pale to read as text on the light grounds, so a swatch value is ink
 * with a small swatch square beside it, as SQUAD draws its A / C / E chips -
 * and a bar's value is plain ink, the bar being the swatch. TONE_ALERT is the
 * inverted block: the accent filled behind the value and the value in the
 * ground colour, the tile band's "alert", so red never rests on a hue that is
 * tan or lime on some schemes. Other tokens (ink, muted, dim) colour the text.
 *
 * Arguments:
 * 0: The app's body <CONTROL>
 * 1: Column [x, y, w, bottom], relative to the body <ARRAY>
 * 2: Lines <ARRAY>
 * 3: Their measure, FUNC(vehicleMeasure)'s answer <ARRAY> (optional, default: measured here)
 *
 * Return Value:
 * None
 *
 * Example:
 * [_body, [0, _top, _w * 0.33, _h], _lines] call tacbft_devices_fnc_vehicleColumn
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_rect", [], [[]], 4], ["_lines", [], [[]]], ["_measure", [], [[]]]];
if (isNull _body) exitWith {};
_rect params ["_x0", "_y", "_w", "_bottom"];
if (count _measure < 4) then {_measure = [_body, _lines] call FUNC(vehicleMeasure)};
_measure params ["", "", "_barLabelW", "_barValueW"];

private _tokens = createHashMap;
private _fnc_tone = {
    params ["_token"];
    if !(_token in _tokens) then {
        _tokens set [_token, [_token] call EFUNC(tacpad,theme)];
    };
    _tokens get _token
};

private _rowH = VEHICLE_ROW_H;
private _pad = PAD * HOST_W;
private _ruleThin = RULE_THIN * pixelH;
private _ruleThick = RULE_THICK * pixelH;
private _barH = _rowH * VEHICLE_BAR_ROW;
private _ink = ["ink"] call _fnc_tone;
private _line = ["line"] call _fnc_tone;
private _muted = ["muted"] call _fnc_tone;
private _accent = ["accent"] call _fnc_tone;
private _ground = ["ground"] call _fnc_tone;
private _swatchH = _rowH * VEHICLE_SWATCH_ROW;
private _swatchW = _swatchH * pixelW / pixelH;
private _blockH = _rowH * VEHICLE_BLOCK_ROW;

// THE BARS' CELLS, MEASURED: the label as wide as the widest bar label, the
// value as wide as the widest value, the bar between. A column narrower than
// its words gives both less, in step, and the bar keeps its least width.
private _barMin = VEHICLE_BAR_MIN_PX * pixelW;
private _barRoom = _w - 4 * _pad - _barMin;
if (_barLabelW + _barValueW > _barRoom && {_barLabelW + _barValueW > 0}) then {
    private _k = (_barRoom max 0) / (_barLabelW + _barValueW);
    _barLabelW = _barLabelW * _k;
    _barValueW = _barValueW * _k;
};

// ONE LINE IN ITS CELL, AT THE ONE SIZE (user, 2026-12-24 screenshot:
// "overlapping text"): never set smaller to fit, and a line wider than its cell
// is cut, letters off its end and VEHICLE_CUT_MARK, until it fits - a line that
// wrapped showed its second half over the row below. Answers the control and
// the width its words take.
private _fnc_line = {
    params ["_cell", "_text", "_colour", "_bold", ["_align", "left"], ["_tracked", false]];
    private _ctrl = [_body, _cell, _text, _colour, VEHICLE_TEXT_ROW, _bold, _align, _tracked, "", false] call EFUNC(tacpad,drawText);
    private _room = _cell select 2;
    private _said = _text;
    while {(ctrlTextWidth _ctrl) > _room && {count _said > 1}} do {
        _said = _said select [0, count _said - 1];
        [_ctrl, _said + VEHICLE_CUT_MARK, _colour, VEHICLE_TEXT_ROW, _bold, _align, false, "", false] call EFUNC(tacpad,retext);
    };
    [_ctrl, (ctrlTextWidth _ctrl) min _room]
};

// A right-aligned value in its cell [x, y, w, h], in its tone; answers the
// width it takes, swatch or block included, so the label beside it can have
// the rest. A swatch square goes left of the text only when asked (a bar row
// has its bar for that).
private _fnc_value = {
    params ["_cell", "_text", "_tone", "_withSwatch"];
    _cell params ["_cx", "_cy", "_cw", "_ch"];
    if (_text isEqualTo "") exitWith {0};

    if (_tone isEqualTo TONE_ALERT) exitWith {
        // Measured first, so the block is as wide as its words and under them.
        ([[_cx, _cy, _cw - 2 * _pad, _ch], _text, _ground, true, "right"] call _fnc_line) params ["_probe", "_tw"];
        ctrlDelete _probe;
        [_body, [_cx + _cw - _tw - 2 * _pad, _cy + (_ch - _blockH) * 0.5, _tw + 2 * _pad, _blockH], _accent] call EFUNC(tacpad,drawFill);
        [[_cx, _cy, _cw - _pad, _ch], _text, _ground, true, "right"] call _fnc_line;
        _tw + 2 * _pad
    };

    if (_tone in [TONE_OK, TONE_WARN]) exitWith {
        private _room = [_cw, _cw - _swatchW - _pad] select _withSwatch;
        ([[_cx + _cw - _room, _cy, _room, _ch], _text, _ink, true, "right"] call _fnc_line) params ["", "_tw"];
        if (!_withSwatch) exitWith {_tw};
        [_body, [_cx + _cw - _tw - _pad - _swatchW, _cy + (_ch - _swatchH) * 0.5, _swatchW, _swatchH], [_tone] call _fnc_tone] call EFUNC(tacpad,drawFill);
        _tw + _pad + _swatchW
    };

    ([_cell, _text, [_tone] call _fnc_tone, true, "right"] call _fnc_line) select 1
};

{
    private _kind = _x select 0;
    private _need = _rowH * ([[1, VEHICLE_HEAD_ROWS] select (_kind isEqualTo "head"), VEHICLE_GAP_ROWS] select (_kind isEqualTo "gap"));

    // The last row that fits says how many did not: every line but the last
    // keeps a row free under it for that.
    private _reserve = [_rowH, 0] select (_forEachIndex isEqualTo (count _lines - 1));
    if (_y + _need + _reserve > _bottom) exitWith {
        private _rest = {(_x select 0) isNotEqualTo "gap"} count (_lines select [_forEachIndex]);
        [[_x0 + _pad, _y, _w - 2 * _pad, _rowH], format ["+%1 MORE", _rest], _muted, true, "right"] call _fnc_line;
    };

    private _inner = _w - 2 * _pad;
    switch (_kind) do {
        case "head": {
            // The title, then its right label in what is left of the line.
            _x params ["", "_title", "_meta"];
            ([[_x0 + _pad, _y, _inner, _rowH], _title, _muted, true, "left", true] call _fnc_line) params ["", "_tw"];
            private _metaW = _inner - _tw - _pad;
            if (_meta isNotEqualTo "" && _metaW > 0) then {
                [[_x0 + _w - _pad - _metaW, _y, _metaW, _rowH], _meta, _muted, false, "right"] call _fnc_line;
            };
            [_body, [_x0 + _pad, _y + _rowH, _inner, _ruleThick], _ink] call EFUNC(tacpad,drawFill);
        };
        case "bar": {
            // The word in the tone and the number plain, or the number in it.
            _x params ["", "_label", "_fill", "_tone", "_value", ["_toneWord", false]];
            private _colour = if (_tone isEqualTo TONE_ALERT) then {_accent} else {[_tone] call _fnc_tone};
            private _barX = _x0 + 2 * _pad + _barLabelW;
            private _valueX = _x0 + _w - _pad - _barValueW;
            private _barW = (_valueX - _pad - _barX) max 0;
            private _barY = _y + (_rowH - _barH) * 0.5;
            [[_x0 + _pad, _y, _barLabelW, _rowH], _label, [_ink, _colour] select _toneWord, false] call _fnc_line;
            [_body, [_barX, _barY, _barW, _barH], _line] call EFUNC(tacpad,drawFill);
            if (_fill > 0) then {
                [_body, [_barX, _barY, _barW * ((_fill max 0) min 1), _barH], _colour] call EFUNC(tacpad,drawFill);
            };
            [[_valueX, _y, _barValueW, _rowH], _value, [_tone, "ink"] select (_toneWord || {_tone in [TONE_OK, TONE_WARN]}), false] call _fnc_value;
            [_body, [_x0 + _pad, _y + _rowH - _ruleThin, _inner, _ruleThin], _line] call EFUNC(tacpad,drawFill);
        };
        case "row": {
            // The value first, right-aligned in what the label leaves - in a
            // column narrower than its words, at least VEHICLE_VALUE_MAX of
            // the line; the label has the rest, all of it when there is no value.
            _x params ["", "_left", "_right", "_leftTone", "_rightTone", "_bold", "_indent"];
            private _in = _indent * VEHICLE_INDENT_PADS * _pad;
            private _labelNeed = [0, [_left, _bold] call EFUNC(tacpad,textWidth)] select (_left isNotEqualTo "");
            private _valueRoom = ((_inner - _in - _pad - _labelNeed) max ((_inner - _in) * VEHICLE_VALUE_MAX)) min (_inner - _in);
            private _used = [[_x0 + _w - _pad - _valueRoom, _y, _valueRoom, _rowH], _right, _rightTone, true] call _fnc_value;
            private _labelW = _inner - _in - ([0, _used + _pad] select (_used > 0));
            if (_labelW > 0) then {
                [[_x0 + _pad + _in, _y, _labelW, _rowH], _left, [_leftTone] call _fnc_tone, _bold] call _fnc_line;
            };
            [_body, [_x0 + _pad, _y + _rowH - _ruleThin, _inner, _ruleThin], _line] call EFUNC(tacpad,drawFill);
        };
    };

    _y = _y + _need;
} forEach _lines;
