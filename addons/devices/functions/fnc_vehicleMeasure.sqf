#include "script_component.hpp"
/*
 * Author: YonV
 * How wide and how tall one column of VEHICLE STATUS needs to be for its lines
 * (FUNC(vehicleLines)) at the one text size, nothing cut (user, 2026-12-24,
 * flight tablet: "the vehicle status screen is still too squished up").
 * FUNC(appVehicle) lays the columns out with it and FUNC(vehicleColumn) draws
 * its bar rows with the widths it answers.
 *
 * Every word is measured as FUNC(vehicleColumn) draws it: values bold, a swatch
 * value with its square, a red value with its block, a magazine with its
 * indent. A head's title is tracked, so it is measured as drawn - a probe line,
 * read and deleted.
 *
 * Arguments:
 * 0: The app's body <CONTROL>
 * 1: Lines <ARRAY>
 *
 * Return Value:
 * 0: Width <NUMBER>
 * 1: Height <NUMBER>
 * 2: Widest bar label <NUMBER>
 * 3: Widest bar value <NUMBER>
 *
 * Example:
 * ([_body, _lines] call tacbft_devices_fnc_vehicleMeasure) params ["_w", "_h", "_barLabelW", "_barValueW"]
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_lines", [], [[]]]];
if (isNull _body || _lines isEqualTo []) exitWith {[0, 0, 0, 0]};

private _rowH = VEHICLE_ROW_H;
private _pad = PAD * HOST_W;
private _swatchW = _rowH * VEHICLE_SWATCH_ROW * pixelW / pixelH;
private _probeW = (ctrlPosition _body) select 2;

private _fnc_w = {
    params ["_text", "_bold"];
    if (_text isEqualTo "") exitWith {0};
    [_text, _bold] call EFUNC(tacpad,textWidth)
};
// A value's width with what FUNC(vehicleColumn) puts beside or behind it.
private _fnc_valueW = {
    params ["_text", "_tone", "_withSwatch"];
    private _tw = [_text, true] call _fnc_w;
    if (_tw isEqualTo 0) exitWith {0};
    if (_tone isEqualTo TONE_ALERT) exitWith {_tw + 2 * _pad};
    if (_withSwatch && {_tone in [TONE_OK, TONE_WARN]}) exitWith {_tw + _pad + _swatchW};
    _tw
};

private _width = 0;
private _height = 0;
private _barLabelW = 0;
private _barValueW = 0;
{
    private _kind = _x select 0;
    switch (_kind) do {
        case "head": {
            _x params ["", "_title", "_meta"];
            private _probe = [_body, [0, 0, _probeW, _rowH], _title, [0, 0, 0, 0], VEHICLE_TEXT_ROW, true, "left", true, "", false] call EFUNC(tacpad,drawText);
            private _titleW = (ctrlTextWidth _probe) + TEXT_SIDES;
            ctrlDelete _probe;
            private _metaW = [_meta, false] call _fnc_w;
            _width = _width max (2 * _pad + _titleW + ([0, _pad + _metaW] select (_metaW > 0)));
            _height = _height + _rowH * VEHICLE_HEAD_ROWS;
        };
        case "bar": {
            _x params ["", "_label", "", "_tone", "_value"];
            _barLabelW = _barLabelW max ([_label, false] call _fnc_w);
            _barValueW = _barValueW max ([_value, _tone, false] call _fnc_valueW);
            _height = _height + _rowH;
        };
        case "row": {
            _x params ["", "_left", "_right", "", "_rightTone", "_bold", "_indent"];
            private _labelW = [_left, _bold] call _fnc_w;
            private _valueW = [_right, _rightTone, true] call _fnc_valueW;
            _width = _width max (2 * _pad + _indent * VEHICLE_INDENT_PADS * _pad + _labelW + ([0, _pad + _valueW] select (_valueW > 0)));
            _height = _height + _rowH;
        };
        default {
            _height = _height + _rowH * VEHICLE_GAP_ROWS;
        };
    };
} forEach _lines;

if (_barLabelW > 0 || _barValueW > 0) then {
    _width = _width max (4 * _pad + _barLabelW + VEHICLE_BAR_MIN_PX * pixelW + _barValueW);
};

[_width, _height, _barLabelW, _barValueW]
