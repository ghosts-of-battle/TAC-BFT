#include "script_component.hpp"
/*
 * Author: YonV
 * A press on the radio board (tacbft_tacpad_fnc_radioPress) done on a TFAR
 * radio, all of it through TFAR's own setters, so its events fire and the
 * other players get the change. TFAR's speaker setter and its second-channel
 * setter are toggles: the second channel goes off when it is set to the one it
 * is on.
 *
 * Arguments:
 * 0: What - RADIO_ACT_* or ACT_* <STRING>
 * 1: Radio - a class name (short range) or [object, radio id] (long range),
 *    "" for the standalone's mutes <STRING, ARRAY>
 * 2: Value <ANY>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["volumeStep", call TFAR_fnc_activeSwRadio, 1] call tacbft_radio_tfar_fnc_act
 *
 * Public: No
 */

params [["_what", "", [""]], ["_radio", "", ["", []]], "_value"];

// The mutes are the standalone extension's own commands, as its keys send them.
if (_what isEqualTo ACT_MIC) exitWith {TFAR_EXTENSION callExtension MUTE_MIC};
if (_what isEqualTo ACT_SOUND) exitWith {TFAR_EXTENSION callExtension MUTE_SOUND};

private _lr = _radio isEqualType [];
if !(_radio in ([[KIND_SR, KIND_LR] select _lr] call FUNC(radios))) exitWith {};

private _last = ([SR_CHANNELS, LR_CHANNELS] select _lr) - 1;
private _fnc_setChannel = [TFAR_fnc_setSwChannel, TFAR_fnc_setLrChannel] select _lr;

switch (_what) do {
    case RADIO_ACT_FREQ: {[_value, _radio] call FUNC(setFrequency)};
    case RADIO_ACT_CHANNEL: {
        private _channel = round parseNumber _value - 1;
        if (_channel < 0 || _channel > _last) exitWith {
            [APP_TITLE, format [NOT_A_CHANNEL, _value, _last + 1]] call EFUNC(notify,notify);
        };
        [_radio, _channel] call _fnc_setChannel;
    };
    case RADIO_ACT_CHANNEL_STEP: {
        private _channel = (_radio call ([TFAR_fnc_getSwChannel, TFAR_fnc_getLrChannel] select _lr)) + _value;
        [_radio, (_channel max 0) min _last] call _fnc_setChannel;
    };
    case RADIO_ACT_VOLUME_STEP: {
        private _volume = (_radio call ([TFAR_fnc_getSwVolume, TFAR_fnc_getLrVolume] select _lr)) + _value;
        [_radio, (_volume max 0) min VOLUME_STEPS] call ([TFAR_fnc_setSwVolume, TFAR_fnc_setLrVolume] select _lr);
    };
    case RADIO_ACT_EAR: {[_radio, EARS find _value] call ([TFAR_fnc_setSwStereo, TFAR_fnc_setLrStereo] select _lr)};
    case RADIO_ACT_SECOND_STEP: {
        private _now = [_radio call ([TFAR_fnc_getAdditionalSwChannel, TFAR_fnc_getAdditionalLrChannel] select _lr)] param [0, SECOND_NONE, [0]];
        private _next = ((_now + _value) max SECOND_NONE) min _last;
        if (_next isEqualTo _now) exitWith {};
        [_radio, [_next, _now] select (_next isEqualTo SECOND_NONE)] call ([TFAR_fnc_setAdditionalSwChannel, TFAR_fnc_setAdditionalLrChannel] select _lr);
    };
    case ACT_ACTIVE: {_radio call ([TFAR_fnc_setActiveSwRadio, TFAR_fnc_setActiveLrRadio] select _lr)};
    case ACT_SPEAKER: {_radio call ([TFAR_fnc_setSwSpeakers, TFAR_fnc_setLrSpeakers] select _lr)};
    case ACT_POWER: {[_radio, !([_radio] call TFAR_fnc_radioOn)] call TFAR_fnc_radioOn};
};
