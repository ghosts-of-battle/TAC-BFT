#include "script_component.hpp"
/*
 * Author: YonV
 * CONTROL's SETTINGS panel (FUNC(appControl)): one row per setting, the small
 * label on the left and a segmented control (FUNC(appSegments)) or a stepper
 * (FUNC(appStepper)) on the right, the rows spread down the panel:
 *
 *   JAM MODE     barrage / spot / sweep / gps / spoof
 *   FREQ FILTER  broadband / targeted - barrage only
 *   TARGET       stepped: a band for barrage, an ES track for spot
 *   TARGET FREQ  stepped through the MHz of the side's tracks - targeted only
 *   PATTERN      omni / sector - the comms modes only
 *   AZIMUTH      the sector's bearing, AZIMUTH_STEP_DEG a press; dim on omni
 *   TX POWER     the vehicle's power steps
 *   DUTY         the duty steps
 *   OPERATION    continuous / auto-engage
 *
 * Every press sends the one change the old EA tab sent (FUNC(jamSet)). A row
 * that does not apply to the mode is drawn dim; spot, spoof and targeted are
 * dim for anyone not ISR, as before - the server refuses them anyway.
 *
 * Arguments:
 * 0: App body <CONTROL>
 * 1: The panel's content rectangle [x, y, w, h] <ARRAY>
 * 2: His jammer (FUNC(jamView)) <HASHMAP>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_body, _rect, _view] call tacbft_ew_fnc_appControlSettings
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_rect", [0, 0, 0, 0], [[]], 4], ["_view", createHashMap, [createHashMap]]];

_rect params ["_sx", "_sy", "_sw", "_sh"];

private _muted = ["muted"] call EFUNC(tacpad,theme);
private _rowH = ROW_H * EGVAR(tacpad,textScale) * EGVAR(tacpad,uiScale) * HOST_H;
private _pad = PAD * HOST_W;
private _padY = PAD * HOST_H;

if !(_view get "hasJammer") exitWith {
    [_body, [_sx + _pad, _sy + _padY * 2, _sw - 2 * _pad, _rowH], "NO JAMMER - NOTHING TO SET", _muted, TEXT_BODY, true] call EFUNC(tacpad,drawText);
};

private _tracks = GVAR(mine) param [1, []];
private _isr = _view get "isr";
private _mode = _view get "mode";
private _band = _view get "band";
private _filt = _view get "filter";
private _targeted = _view get "targeted";
private _freq = _view get "freq";
private _pat = _view get "pattern";
private _azimuth = _view get "azimuth";
private _bands = VEHICLE_BANDS;
private _powers = POWER_VEHICLE;
private _barrage = _mode isEqualTo MODE_BARRAGE;
private _patternable = _mode in [MODE_BARRAGE, MODE_SPOT, MODE_SWEEP];

// Arrows round a readout: the changes either side of the current one in a
// list, wrapping.
private _fnc_steps = {
    params ["_choices", "_current"];
    private _n = count _choices;
    if (_n == 0) exitWith {[[], []]};
    [_choices select ((((_current max 0) - 1) + _n) mod _n), _choices select (((_current max -1) + 1) mod _n)]
};

// TARGET: a band for barrage, an ES track for spot.
private _targets = switch (_mode) do {
    case MODE_BARRAGE: {_bands apply {["band", _x]}};
    case MODE_SPOT: {_tracks apply {["track", _x select 0]}};
    default {[]};
};
private _targetAt = switch (_mode) do {
    case MODE_BARRAGE: {_bands find _band};
    case MODE_SPOT: {_tracks findIf {(_x select 0) isEqualTo (_view get "track")}};
    default {-1};
};
private _targetShown = switch (_mode) do {
    case MODE_BARRAGE: {_band};
    case MODE_SPOT: {[_view get "track", "NO ES TRACK"] select (_targets isEqualTo [] || (_view get "track") isEqualTo "")};
    default {_view get "what"};
};

// TARGET FREQ: the MHz of the side's tracks a vehicle jammer reaches, low to
// high, one change per frequency.
private _heard = [];
{
    if ((_x select 1) in _bands) then {_heard pushBack [_x param [11, 0], _x select 0]};
} forEach _tracks;
_heard sort true;
private _mhzs = [];
private _tunes = [];
{
    _x params ["_m", "_id"];
    if (_m in _mhzs) then {continue};
    _mhzs pushBack _m;
    _tunes pushBack ["freq", _id];
} forEach _heard;
private _tuneShown = switch (true) do {
    case (!_barrage): {"BARRAGE ONLY"};
    case (!_targeted): {"BROADBAND - WHOLE BAND"};
    case (_tunes isEqualTo []): {"NO ES TRACK"};
    case (_freq <= 0): {"NOT TUNED"};
    default {format ["%1 MHZ", [_freq] call FUNC(mhzText)]};
};

private _azLive = _patternable && _pat isEqualTo PATTERN_SECTOR;
private _azShown = [format ["OMNI %1 %2", MIDDOT, _view get "azText"], _view get "azText"] select _azLive;

// [label, "seg", cells] or [label, "step", [shown, prev, next, live]].
private _rows = [
    ["JAM MODE", "seg", MODES apply {[toUpper _x, _x isEqualTo _mode, ["mode", _x], _isr || {!(_x in MODES_ISR)}]}],
    ["FREQ FILTER", "seg", FILTERS apply {[toUpper _x, _x isEqualTo _filt, ["filter", _x], _barrage && {_isr || _x isNotEqualTo FILTER_TARGETED}]}],
    ["TARGET", "step", [_targetShown] + ([_targets, _targetAt] call _fnc_steps) + [_targets isNotEqualTo []]],
    ["TARGET FREQ", "step", [_tuneShown] + ([_tunes, _mhzs find _freq] call _fnc_steps) + [_targeted && {_tunes isNotEqualTo []}]],
    ["PATTERN", "seg", [
        ["OMNI", _pat isEqualTo PATTERN_OMNI, ["pattern", PATTERN_OMNI], _patternable],
        [format ["SECTOR %1", SECTOR_WIDTH_DEG], _pat isEqualTo PATTERN_SECTOR, ["pattern", PATTERN_SECTOR], _patternable]
    ]],
    ["AZIMUTH", "step", [_azShown, ["azimuth", _azimuth - AZIMUTH_STEP_DEG], ["azimuth", _azimuth + AZIMUTH_STEP_DEG], _azLive]],
    ["TX POWER", "seg", _powers apply {
        [format ["%1 W", round ((10 ^ (_x / 10)) / MW_PER_W)], (_powers find _x) isEqualTo (_view get "power"), ["power", _powers find _x], true]
    }],
    ["DUTY", "seg", DUTY_STEPS apply {
        [format ["%1%2", round (_x * PERCENT), "%"], (DUTY_STEPS find _x) isEqualTo (_view get "duty"), ["duty", DUTY_STEPS find _x], true]
    }],
    ["OPERATION", "seg", OPERATIONS apply {
        [["CONTINUOUS", "AUTO-ENGAGE"] select (_x isEqualTo OP_AUTO), _x isEqualTo (_view get "op"), ["operation", _x], true]
    }]
];

private _fnc_send = {
    params ["_ctrl"];
    [player, [_ctrl getVariable [QGVAR(data), []]]] call FUNC(jamSet);
};

// The rows spread down the panel, never closer than a cell and its air.
private _cellH = _rowH * CELL_ROWS;
private _step = ((_sh - 2 * _padY) / count _rows) max (_cellH + _rowH * ROW_AIR);
private _labelW = _sw * CONTROL_LABEL_W;
private _cx = _sx + _labelW;
private _cw = _sx + _sw - _pad - _cx;
private _y = _sy + _padY + (_step - _cellH) / 2;
{
    _x params ["_label", "_kind", "_spec"];
    [_body, [_sx + _pad * 2, _y, _labelW - _pad * 2, _cellH], _label, _muted, TEXT_LABEL, true, "left", count _label <= LABEL_TRACK_MAX] call EFUNC(tacpad,drawText);
    if (_kind isEqualTo "seg") then {
        [_body, [_cx, _y, _cw, _cellH], _spec, _fnc_send] call FUNC(appSegments);
    } else {
        _spec params ["_shown", "_prev", "_next", "_live"];
        [_body, [_cx, _y, _cw, _cellH], _shown, _prev, _next, _live, _fnc_send] call FUNC(appStepper);
    };
    _y = _y + _step;
} forEach _rows;
