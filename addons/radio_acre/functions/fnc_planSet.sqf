#include "script_component.hpp"
/*
 * Author: YonV
 * Sets one radio from the player's radio layout (the mission's radio.hpp,
 * tacbft_common_fnc_radioPlanEntry, by the radio's base class or its short
 * name). The PRC-148, PRC-152 and PRC-117F take each channel's name (on the
 * radio's own screen), transmit and receive frequency and power; every radio
 * keeps the channel it is on (user, 2026-12-20: "don't do that"). What the layout
 * leaves out stays as the radio has it.
 *
 * Arguments:
 * 0: Radio id <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_radio] call tacbft_radio_acre_fnc_planSet
 *
 * Public: No
 */

params [["_radio", "", [""]]];

private _base = [_radio] call acre_api_fnc_getBaseRadio;
private _entry = [_base] call EFUNC(common,radioPlanEntry);
if (_entry isEqualTo []) exitWith {};
_entry params ["", "", "", "", "", "_channels"];

private _label = CHANNEL_LABELS getOrDefault [_base, ""];
if (_label isNotEqualTo "") then {
    private _cfg = configFile >> "CfgWeapons" >> _base;
    private _min = getNumber (_cfg >> BAND_MIN_CFG) / HZ_PER_MHZ;
    private _max = getNumber (_cfg >> BAND_MAX_CFG) / HZ_PER_MHZ;
    private _fnc_inBand = {_this > 0 && {_max <= 0 || {_this >= _min && _this <= _max}}};
    private _kept = [_radio, "getState", "channels"] call acre_sys_data_fnc_dataEvent;
    if (isNil "_kept" || {!(_kept isEqualType [])}) exitWith {};

    {
        _x params ["_number", "_name", "_tx", "_rx", "_power"];
        private _channel = _kept param [_number - 1, locationNull];
        if (isNull _channel) then {continue};
        if (_name isNotEqualTo "") then {_channel setVariable [_label, _name]};
        if (_tx call _fnc_inBand) then {_channel setVariable ["frequencyTX", _tx]};
        if (_rx call _fnc_inBand) then {_channel setVariable ["frequencyRX", _rx]};
        if (_power > 0) then {_channel setVariable ["power", _power]};
        // As FUNC(setFrequency): the PRC-148 takes one channel at a time.
        if (_base in BASES_CHANNEL_DATA) then {
            [_radio, "setChannelData", [_number - 1, _channel]] call acre_sys_data_fnc_dataEvent;
        };
    } forEach _channels;
    if (_base in BASES_STATE) then {
        [_radio, "setState", ["channels", _kept]] call acre_sys_data_fnc_dataEvent;
    };
};
