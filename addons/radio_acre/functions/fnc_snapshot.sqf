#include "script_component.hpp"
/*
 * Author: YonV
 * What a saved setup keeps of the ACRE radios carried: per radio its type,
 * key, channel, frequency, volume, ear and speaker, and which one is active.
 * Radios are kept by type, never by id - the ids change every mission.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * [[type, key index, active, channel, MHz, volume, ear, speaker], ...] <ARRAY>
 *
 * Example:
 * [] call tacbft_radio_acre_fnc_snapshot
 *
 * Public: No
 */

private _current = [[] call acre_api_fnc_getCurrentRadio] param [0, "", [""]];
private _keys = [] call acre_api_fnc_getMultiPushToTalkAssignment;

(([] call acre_api_fnc_getCurrentRadioList) select {([_x] call acre_api_fnc_getRadioVolume) >= 0}) apply {
    private _base = [_x] call acre_api_fnc_getBaseRadio;
    private _channel = -1;
    if (_base in BASES_STEPPED) then {_channel = [_x] call acre_api_fnc_getRadioChannel};
    [
        _base,
        _keys find _x,
        _x isEqualTo _current,
        _channel,
        [_x] call FUNC(frequency),
        [_x] call acre_api_fnc_getRadioVolume,
        [_x] call acre_api_fnc_getRadioSpatial,
        [_x] call acre_api_fnc_isRadioSpeaker
    ]
}
