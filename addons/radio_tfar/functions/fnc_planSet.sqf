#include "script_component.hpp"
/*
 * Author: YonV
 * Sets one radio from the player's radio layout (the mission's radio.hpp,
 * tacbft_common_fnc_radioPlanEntry): each channel's frequency. The channel it
 * is on stays the player's (user, 2026-12-20: "don't do that"); the rest stays
 * as the radio has it.
 *
 * Arguments:
 * 0: Radio, a short range id or a long range [object, setting] <STRING, ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_radio] call tacbft_radio_tfar_fnc_planSet
 *
 * Public: No
 */

params [["_radio", "", ["", []]]];

private _isLr = _radio isEqualType [];
private _entry = [[KIND_SR, KIND_LR] select _isLr] call EFUNC(common,radioPlanEntry);
if (_entry isEqualTo []) exitWith {};
_entry params ["", "", "", "", "", "_channels"];
([[SR_FREQ_MIN, SR_FREQ_MAX, SR_CHANNELS], [LR_FREQ_MIN, LR_FREQ_MAX, LR_CHANNELS]] select _isLr) params ["_min", "_max", "_count"];

private _settings = + (_radio call ([TFAR_fnc_getSwSettings, TFAR_fnc_getLrSettings] select _isLr));
private _freqs = _settings param [OFFSET_FREQS, [], [[]]];
{
    _x params ["_number", "", "_mhz"];
    if (_number > _count || _mhz < _min || _mhz > _max) then {continue};
    _freqs set [_number - 1, [_mhz toFixed FREQ_SET_DECIMALS, _mhz toFixed 0] select ((round (_mhz * FREQ_ROUND)) mod FREQ_ROUND == 0)];
} forEach _channels;
_settings set [OFFSET_FREQS, _freqs];
[_radio, _settings] call ([TFAR_fnc_setSwSettings, TFAR_fnc_setLrSettings] select _isLr);
