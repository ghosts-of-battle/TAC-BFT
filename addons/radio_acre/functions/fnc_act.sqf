#include "script_component.hpp"
/*
 * Author: YonV
 * A press on the radio board (tacbft_tacpad_fnc_radioPress) done on an ACRE
 * radio. All of it is ACRE's public API but the frequency (FUNC(setFrequency)).
 * ACRE holds a channel above the radio's last one at the last one itself.
 *
 * A key taken by a radio swaps with the radio that had it, so no two radios
 * share a key and none loses its place.
 *
 * Arguments:
 * 0: What - RADIO_ACT_* or ACT_* <STRING>
 * 1: Radio id <STRING>
 * 2: Value <ANY>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["volumeStep", "ACRE_PRC152_ID_1", 1] call tacbft_radio_acre_fnc_act
 *
 * Public: No
 */

params [["_what", "", [""]], ["_radio", "", [""]], "_value"];

// A rack radio of the seat not yet in use: use it (EFUNC(common,acreUseRack)).
if !([_radio] call EFUNC(common,acreUseRack)) exitWith {};

switch (_what) do {
    case RADIO_ACT_FREQ: {[_value, _radio] call FUNC(setFrequency)};
    case RADIO_ACT_CHANNEL: {
        private _channel = round parseNumber _value;
        if (_channel < 1) exitWith {[APP_TITLE, format [NOT_A_CHANNEL, _value]] call EFUNC(notify,notify)};
        [_radio, _channel] call acre_api_fnc_setRadioChannel;
    };
    case RADIO_ACT_CHANNEL_STEP: {
        private _channel = [_radio] call acre_api_fnc_getRadioChannel;
        if !(_channel isEqualType 0) exitWith {};
        [_radio, (_channel + _value) max 1] call acre_api_fnc_setRadioChannel;
    };
    case RADIO_ACT_VOLUME_STEP: {
        private _steps = round (([_radio] call acre_api_fnc_getRadioVolume) * VOLUME_STEPS) + _value;
        [_radio, ((_steps max 0) min VOLUME_STEPS) / VOLUME_STEPS] call acre_api_fnc_setRadioVolume;
    };
    case RADIO_ACT_EAR: {[_radio, EARS_TO_ACRE get _value] call acre_api_fnc_setRadioSpatial};
    case ACT_ACTIVE: {[_radio] call acre_api_fnc_setCurrentRadio};
    case ACT_SPEAKER: {[_radio, !([_radio] call acre_api_fnc_isRadioSpeaker)] call acre_api_fnc_setRadioSpeaker};
    case ACT_PTT: {
        private _keys = + ([] call acre_api_fnc_getMultiPushToTalkAssignment);
        private _from = _keys find _radio;
        if (_from < 0 || _value >= count _keys) exitWith {};
        _keys set [_from, _keys select _value];
        _keys set [_value, _radio];
        [_keys] call acre_api_fnc_setMultiPushToTalkAssignment;
    };
};
