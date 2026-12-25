#include "script_component.hpp"
/*
 * Author: YonV
 * The radio rows with TFAR or ACRE (user, 2026-12-20: "a second chip row if
 * there is a second radio, 3rd if 3 radios ... need to say what the radio is in
 * a short form"): a row per radio carried (tacbft_common_fnc_netRadios), its
 * short name, and a chip per channel the player's radio layout gives that kind
 * of radio, by its name (tacbft_common_fnc_radioPlanEntry). A radio the layout
 * leaves out shows its first RADIO_FALLBACK_CHANNELS. A channel with no name is
 * its frequency (the PRC-343: B bank CH channel; another ACRE radio: its
 * preset's name if any). The channel the radio is on is lit.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Per radio [short name, radio, chips], a chip [name, on, ear (on the lit one),
 * transmitting, channel number]; [] with no radio or another voice system <ARRAY>
 *
 * Example:
 * [] call tacbft_devices_fnc_netChannels
 *
 * Public: No
 */

// A CHANNEL THE MISSION'S RADIO CARD DOES NOT NAME (user, 2026-12-24: "those
// channels are their frequency until a name is assigned ... Acre does have
// names, so that field can go into chips. But if it's a 343, it should just be
// bank ... and then the channel"): the PRC-343 its bank and channel; another
// ACRE radio the name its preset gives the channel, else its frequency; TFAR
// the channel's frequency.
private _fnc_unnamed = {
    params ["_radio", "_kind", "_number"];
    if (_kind isEqualTo RADIO_343_BASE) exitWith {
        format [RADIO_CHIP_BANK, floor ((_number - 1) / RADIO_343_BANK) + 1, ((_number - 1) mod RADIO_343_BANK) + 1]
    };
    private _out = "";
    if (_radio isEqualType "" && {(_kind find RADIO_ACRE_PREFIX) == 0} && {!isNil "acre_api_fnc_getPresetChannelField"}) then {
        private _preset = [_kind] call acre_api_fnc_getPreset;
        private _label = [_kind, _preset, _number, "label"] call acre_api_fnc_getPresetChannelField;
        if (!isNil "_label" && {_label isEqualType ""}) then {_out = trim _label};
        if (_out isEqualTo "") then {
            private _freq = [_kind, _preset, _number, "frequencyTX"] call acre_api_fnc_getPresetChannelField;
            if (!isNil "_freq" && {_freq isEqualType 0}) then {_out = str _freq};
        };
    } else {
        if (!isNil "TFAR_fnc_getChannelFrequency") then {
            _out = [[_radio, _number] call TFAR_fnc_getChannelFrequency] param [0, "", [""]];
        };
    };
    [_out, format [RADIO_CHIP_FALLBACK, _number]] select (_out isEqualTo "")
};

([] call EFUNC(common,netRadios)) apply {
    _x params ["_radio", "_short", "_kind", "_channel", "_ear", "_tx"];
    private _channels = ([_kind] call EFUNC(common,radioPlanEntry)) param [5, []];
    if (_channels isEqualTo []) then {
        for "_n" from 1 to RADIO_FALLBACK_CHANNELS do {_channels pushBack [_n, ""]};
    };
    private _chips = _channels apply {
        _x params ["_number", "_name"];
        if (_name isEqualTo "") then {_name = [_radio, _kind, _number] call _fnc_unnamed};
        private _on = _number isEqualTo _channel;
        [toUpper _name, _on, ["", _ear] select _on, _on && _tx, _number]
    };
    [_short, _radio, _chips]
}
