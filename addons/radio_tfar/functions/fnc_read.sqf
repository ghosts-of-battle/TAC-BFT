#include "script_component.hpp"
/*
 * Author: YonV
 * The TFAR radios carried (FUNC(radios)), short range first, as the radio
 * board shows them (tacbft_tacpad_fnc_radioBoard). With Task Force Radio
 * Standalone the board also gets its microphone and speaker mutes.
 *
 * Checked against the source of both builds (D:\Git\task-force-arma-3-radio,
 * D:\Git\task-force-radio-standalone). Channels are shown 1-based, TFAR's are
 * 0-based; its volume is 0 to VOLUME_STEPS; its ear is 0 both, 1 left, 2
 * right. The second channel is TFAR's additional channel, -1 for none; only
 * some short-range radios have one ("tf_additional_channel"). The mutes are
 * the first two characters of the standalone extension's MUTE_STATE.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * [radios, top buttons], as tacbft_tacpad_fnc_radioBoard takes them <ARRAY>
 *
 * Example:
 * [] call tacbft_radio_tfar_fnc_read
 *
 * Public: No
 */

private _out = [];
{
    private _kind = _x;
    private _lr = _kind isEqualTo KIND_LR;
    private _active = if (_lr) then {
        [call TFAR_fnc_activeLrRadio] param [0, [], [[]]]
    } else {
        [call TFAR_fnc_activeSwRadio] param [0, "", [""]]
    };
    {
        private _radio = _x;
        private _cfg = if (_lr) then {configOf (_radio select 0)} else {configFile >> "CfgWeapons" >> _radio};
        private _channel = _radio call ([TFAR_fnc_getSwChannel, TFAR_fnc_getLrChannel] select _lr);
        private _freq = _radio call ([TFAR_fnc_getSwFrequency, TFAR_fnc_getLrFrequency] select _lr);
        private _volume = _radio call ([TFAR_fnc_getSwVolume, TFAR_fnc_getLrVolume] select _lr);
        private _ear = _radio call ([TFAR_fnc_getCurrentSwStereo, TFAR_fnc_getCurrentLrStereo] select _lr);
        private _speaker = _radio call ([TFAR_fnc_getSwSpeakers, TFAR_fnc_getLrSpeakers] select _lr);
        private _on = [_radio] call TFAR_fnc_radioOn;

        private _second = "";
        if (_lr || {getNumber (_cfg >> SECOND_CFG) > 0}) then {
            private _number = [_radio call ([TFAR_fnc_getAdditionalSwChannel, TFAR_fnc_getAdditionalLrChannel] select _lr)] param [0, SECOND_NONE, [0]];
            _second = [format [CHANNEL_FORMAT, _number + 1], SECOND_OFF] select (_number < 0);
        };

        // A button per channel, its name from the player's radio layout (user,
        // 2026-12-22: "put the channels across the top").
        private _channels = [];
        for "_n" from 1 to ([SR_CHANNELS, LR_CHANNELS] select _lr) do {
            _channels pushBack [[_kind, _n] call FUNC(channelName), _n isEqualTo (_channel + 1), RADIO_ACT_CHANNEL, str _n];
        };

        _out pushBack createHashMapFromArray [
            ["id", _radio],
            ["kind", _kind],
            ["name", getText (_cfg >> "displayName")],
            ["power", ["OFF", "ON"] select _on],
            ["freq", format [FREQ_FORMAT, if (_freq isEqualType 0) then {_freq toFixed FREQ_DECIMALS} else {_freq}]],
            ["freqSet", true],
            ["channel", [_kind, _channel + 1] call FUNC(channelName)],
            ["channels", _channels],
            ["channelsOnly", true],
            ["channelBox", str (_channel + 1)],
            ["channelSet", true],
            ["volume", (_volume max 0) / VOLUME_STEPS],
            ["ear", EARS param [_ear, RADIO_EAR_BOTH]],
            ["second", _second],
            ["chips", [
                ["ACTIVE", _radio isEqualTo _active, ACT_ACTIVE, ""],
                ["SPEAKER", _speaker, ACT_SPEAKER, ""],
                ["POWER", _on, ACT_POWER, ""]
            ]]
        ];
    } forEach ([_kind] call FUNC(radios));
} forEach [KIND_SR, KIND_LR];

private _top = [];
if (GVAR(standalone)) then {
    private _state = TFAR_EXTENSION callExtension MUTE_STATE;
    _top = [
        ["MUTE MIC", (_state select [0, 1]) isEqualTo "1", ACT_MIC, ""],
        ["MUTE SOUND", (_state select [1, 1]) isEqualTo "1", ACT_SOUND, ""]
    ];
};

[_out, _top]
