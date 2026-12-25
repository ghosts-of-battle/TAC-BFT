#include "script_component.hpp"
/*
 * Author: YonV
 * The player's radio layout (the mission's radio.hpp) as TFAR's own default for
 * the radios he is given next: the unit's TFAR_freq_sr and TFAR_freq_lr, which
 * TFAR reads first when it makes a radio's settings (TFAR
 * fnc_getDefaultRadioSettings). TFAR's counterpart of ACRE's preset; F3 set the
 * side's frequencies the same way (tf_freq_west, now deprecated by TFAR). The
 * radios he carries are set by FUNC(planSet). Again when the layout, the pick or
 * the unit changes.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_radio_tfar_fnc_defaults
 *
 * Public: No
 */

private _layout = [] call EFUNC(common,radioLayout);
if (_layout isEqualTo []) exitWith {};
private _unit = call CBA_fnc_currentUnit;
private _stamp = hashValue [_layout, EGVAR(common,radioLayoutStamp), _unit];
if (_stamp isEqualTo GVAR(defaultsStamp)) exitWith {};
GVAR(defaultsStamp) = _stamp;

{
    _x params ["_kind", "_isSr", "_var", "_min", "_max", "_count"];
    private _entry = [_kind] call EFUNC(common,radioPlanEntry);
    if (_entry isEqualTo []) then {continue};
    private _freqs = +(([_isSr, _unit] call TFAR_fnc_getDefaultRadioSettings) param [OFFSET_FREQS, [], [[]]]);
    {
        _x params ["_number", "", "_mhz"];
        if (_number > _count || _mhz < _min || _mhz > _max) then {continue};
        _freqs set [_number - 1, [_mhz toFixed FREQ_SET_DECIMALS, _mhz toFixed 0] select ((round (_mhz * FREQ_ROUND)) mod FREQ_ROUND == 0)];
    } forEach (_entry # 5);
    _unit setVariable [_var, _freqs, true];
} forEach [
    [KIND_SR, true, DEFAULT_SR_VAR, SR_FREQ_MIN, SR_FREQ_MAX, SR_CHANNELS],
    [KIND_LR, false, DEFAULT_LR_VAR, LR_FREQ_MIN, LR_FREQ_MAX, LR_CHANNELS]
];
