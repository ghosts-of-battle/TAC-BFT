#include "script_component.hpp"
/*
 * Author: YonV
 * Client: his jammer as the EW app's tabs read it - the slice's jammer
 * (FUNC(publish), index 5) unpacked, and what the tabs work out from it: on
 * the air, battery flat, targeted, the bands it sits on, what it is aimed at
 * in words, the state word (TRANSMITTING / STANDBY / AUTO STANDBY / THERMAL
 * CUTOUT / BATTERY FLAT) and what AUTO is doing. One reader, so CONTROL,
 * SPECTRUM and INTERCEPT cannot disagree about his set.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * The view <HASHMAP>
 *
 * Example:
 * private _view = [] call tacbft_ew_fnc_jamView
 *
 * Public: No
 */

GVAR(mine) params ["", ["_tracks", []], "", "", ["_kit", []], ["_jam", []]];
_kit params ["", ["_hasJammer", false], "", ["_isr", false]];
_jam params [
    ["_mode", MODE_BARRAGE], ["_band", ""], ["_track", ""], ["_net", ""], ["_power", 0],
    ["_duty", count DUTY_STEPS - 1], ["_on", false], ["_dBm", 0], ["_radius", 0],
    ["_devId", ""], ["_tx", false], ["_operation", []], ["_pattern", []], ["_filter", []], ["_powerSys", []]
];
_operation params [["_op", OP_CONTINUOUS], ["_engaged", false], ["_engagedWhy", ""]];
_pattern params [["_pat", PATTERN_OMNI], ["_azimuth", 0]];
_filter params [["_filt", FILTER_BROADBAND], ["_freq", 0]];
_powerSys params [["_wh", 0], ["_whFull", 1], ["_heat", 0], ["_cutout", false], ["_gen", false], ["_fuel", 0], ["_wIn", 0], ["_wDraw", 0]];

private _bands = VEHICLE_BANDS;
private _onAir = _hasJammer && _tx;
private _flat = !_gen && _wh <= 0;
private _targeted = _mode isEqualTo MODE_BARRAGE && _filt isEqualTo FILTER_TARGETED;

// The bands it sits on right now: the barrage band, every band on a sweep,
// the spot target's band. GPS and spoof sit on no comms band.
private _jammedBands = if (!_onAir) then {[]} else {
    switch (_mode) do {
        case MODE_BARRAGE: {[_band]};
        case MODE_SWEEP: {_bands};
        case MODE_SPOT: {
            private _t = _tracks param [_tracks findIf {(_x select 0) isEqualTo _track}, []];
            [_t param [1, ""]] - [""]
        };
        default {[]};
    }
};

// What it is aimed at, in words.
private _what = switch (_mode) do {
    case MODE_BARRAGE: {
        switch (true) do {
            case (!_targeted): {format ["%1 BROADBAND", _band]};
            case (_freq <= 0): {format ["%1 - TUNE A FREQUENCY", _band]};
            default {format ["%1 MHZ", [_freq] call FUNC(mhzText)]};
        }
    };
    case MODE_SPOT: {[format ["%1 - %2", _track, _net], "NO TARGET"] select (_track isEqualTo "")};
    case MODE_SWEEP: {_bands joinString " / "};
    default {format ["RADIUS %1 M", round _radius]};
};

private _stateText = switch (true) do {
    case (!_hasJammer): {"NO JAMMER"};
    case (_tx): {"TRANSMITTING"};
    case (_on && _cutout): {"THERMAL CUTOUT"};
    case (_on && _flat): {"BATTERY FLAT"};
    case (_on): {"AUTO STANDBY"};
    default {"STANDBY"};
};

// OPERATION, and what AUTO is doing: engaged on what, or waiting.
private _autoText = switch (true) do {
    case (_op isNotEqualTo OP_AUTO): {"ON WHEN SWITCHED ON"};
    case (_engaged): {format ["ENGAGED - %1", _engagedWhy]};
    default {"STANDBY - NOTHING HOSTILE"};
};

createHashMapFromArray [
    ["hasJammer", _hasJammer], ["isr", _isr], ["mode", _mode], ["band", _band], ["track", _track],
    ["net", _net], ["power", _power], ["duty", _duty], ["on", _on], ["dBm", _dBm], ["radius", _radius],
    ["devId", _devId], ["tx", _tx], ["op", _op], ["engaged", _engaged], ["pattern", _pat],
    ["azimuth", _azimuth], ["filter", _filt], ["freq", _freq], ["wh", _wh], ["whFull", _whFull],
    ["heat", _heat], ["cutout", _cutout], ["gen", _gen], ["fuel", _fuel], ["wIn", _wIn], ["wDraw", _wDraw],
    ["onAir", _onAir], ["flat", _flat], ["targeted", _targeted], ["jammedBands", _jammedBands],
    ["what", _what], ["stateText", _stateText], ["autoText", _autoText],
    ["azText", format ["%1%2", [_azimuth, AZIMUTH_DIGITS] call CBA_fnc_formatNumber, DEGREE_SIGN]]
]
