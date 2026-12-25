#include "script_component.hpp"
/*
 * Author: YonV
 * Sets the frequency of the channel an ACRE radio is on, the way ACRE's own
 * screens do it (read from ACRE2's source, D:\Git\acre2; FUNC(act)'s RADIO_ACT_FREQ):
 * - PRC-152, PRC-117F: the channel's frequencyTX / RX in the radio's
 *   "channels" state, as their PGM menus save it (setState)
 * - PRC-148, SEM 52 SL: the channel's data through setChannelData, as the
 *   PRC-148's channel menu saves it
 * - PRC-77, SEM 70 (tuned sets): ACRE's public acre_api_fnc_setupRadios with
 *   [MHz, kHz] - it tunes the first carried set of that type
 * - PRC-343, BF-888S: fixed channels, nothing to set (FUNC(read) offers no box)
 * Only the tuned sets go through ACRE's public API; the rest use
 * acre_sys_data_fnc_dataEvent, which ACRE marks Public: No.
 *
 * The band is checked per radio from ACRE's config values
 * (acre_arsenalStats_frequencyMin / Max on the base class): PRC-152, 117F,
 * 148 30-512 MHz, PRC-77 30-80. ACRE gives the SEM 52 SL and SEM 70 46 kHz to
 * 65.975 MHz (46e3 in its config), so their floor is that loose.
 * Not checked in game: any of it. ACRE's own menus also check the step (the
 * PRC-148: 5 or 6.25 kHz); this does not.
 *
 * Arguments:
 * 0: Typed frequency, MHz <STRING>
 * 1: Radio id <STRING>
 *
 * Return Value:
 * Set <BOOL>
 *
 * Example:
 * ["43.5", "ACRE_PRC152_ID_1"] call tacbft_radio_acre_fnc_setFrequency
 *
 * Public: No
 */

params [["_typed", "", [""]], ["_radio", "", [""]]];

private _mhz = parseNumber _typed;
if (_mhz <= 0) exitWith {
    [APP_TITLE, format [NOT_A_FREQ, _typed]] call EFUNC(notify,notify);
    false
};
if (_radio isEqualTo "") exitWith {false};
private _base = [_radio] call acre_api_fnc_getBaseRadio;

// THE RADIO'S BAND, from ACRE's own config (BAND_MIN_CFG / BAND_MAX_CFG).
private _cfg = configFile >> "CfgWeapons" >> _base;
private _min = getNumber (_cfg >> BAND_MIN_CFG) / HZ_PER_MHZ;
private _max = getNumber (_cfg >> BAND_MAX_CFG) / HZ_PER_MHZ;
if (_max > 0 && {_mhz < _min || _mhz > _max}) exitWith {
    [APP_TITLE, format [NOT_IN_BAND, _typed, _min, _max]] call EFUNC(notify,notify);
    false
};

if (_base in BASES_TUNED) exitWith {
    [[_base, [floor _mhz, round ((_mhz - floor _mhz) * KHZ_PER_MHZ)]]] call acre_api_fnc_setupRadios
};
if !(_base in (BASES_STATE + BASES_CHANNEL_DATA)) exitWith {false};

private _index = [_radio, "getCurrentChannel"] call acre_sys_data_fnc_dataEvent;
private _channels = [_radio, "getState", "channels"] call acre_sys_data_fnc_dataEvent;
if (isNil "_index" || {isNil "_channels"} || {!(_channels isEqualType [])}) exitWith {false};
private _channel = _channels param [_index, locationNull];
if (isNull _channel) exitWith {false};
_channel setVariable ["frequencyTX", _mhz];
_channel setVariable ["frequencyRX", _mhz];
if (_base in BASES_STATE) then {
    _channels set [_index, _channel];
    [_radio, "setState", ["channels", _channels]] call acre_sys_data_fnc_dataEvent;
} else {
    [_radio, "setChannelData", [_index, _channel]] call acre_sys_data_fnc_dataEvent;
};
true
