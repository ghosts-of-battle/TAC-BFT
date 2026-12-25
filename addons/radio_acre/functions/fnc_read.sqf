#include "script_component.hpp"
/*
 * Author: YonV
 * Every ACRE radio the player carries, the active one first, as the radio
 * board shows them (tacbft_tacpad_fnc_radioBoard).
 *
 * Checked against ACRE2's source (D:\Git\acre2). Volume, ear, keys, speaker
 * and power come from its public API. The channel's name is the radio's own
 * "getChannelDescription" (every radio answers it) and the frequency is
 * FUNC(frequency): both go through acre_sys_data_fnc_dataEvent, which ACRE
 * marks Public: No. A radio ACRE has not set up yet gives volume -1 and is
 * shown by name only.
 *
 * SR or LR: ACRE gives no range. SR_BASES is our own list.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * [radios, top buttons], as tacbft_tacpad_fnc_radioBoard takes them <ARRAY>
 *
 * Example:
 * [] call tacbft_radio_acre_fnc_read
 *
 * Public: No
 */

private _current = [[] call acre_api_fnc_getCurrentRadio] param [0, "", [""]];
private _radios = ([] call acre_api_fnc_getCurrentRadioList) select {_x isEqualType ""};
// AND THE VEHICLE'S RACKS the seat reaches, in use or not (user, 2026-12-24,
// the aircraft tablet: "I need to edit the racks that are in the vehicle"),
// named VEH.
private _racks = [] call EFUNC(common,acreSeatRacks);
_radios = _radios + (_racks - _radios);
if (_current in _radios) then {_radios = [_current] + (_radios - [_current])};
private _keys = [] call acre_api_fnc_getMultiPushToTalkAssignment;
private _keyCount = PTT_KEYS min count _radios;

[_radios apply {
    private _radio = _x;
    private _base = [_radio] call acre_api_fnc_getBaseRadio;
    private _volume = [_radio] call acre_api_fnc_getRadioVolume;
    private _ready = _volume >= 0;

    private _number = -1;
    private _channel = CHANNEL_UNKNOWN;
    private _freq = FREQ_NONE;
    private _power = "";
    if (_ready) then {
        _number = [_radio] call acre_api_fnc_getRadioChannel;
        private _name = [_radio, "getChannelDescription"] call acre_sys_data_fnc_dataEvent;
        if (!isNil "_name" && {_name isEqualType ""}) then {_channel = _name};
        _freq = [_radio] call FUNC(frequency);
        _power = ["OFF", "ON"] select (([_radio] call acre_api_fnc_getRadioOnOffState) in [1, true]);
    };

    // A button per channel the player's radio layout names (user, 2026-12-22:
    // "put the channels across the top"). An ACRE radio has more channels than
    // fit, so the CHANNEL line stays under them.
    private _channels = [];
    if (_ready && {_base in BASES_STEPPED}) then {
        {
            _x params ["_n", "_label"];
            _channels pushBack [format [CHANNEL_NAMED, _n, _label], _n isEqualTo _number, RADIO_ACT_CHANNEL, str _n];
        } forEach (([_base] call EFUNC(common,radioPlanEntry)) param [5, []]);
    };

    private _chips = [["ACTIVE", _radio isEqualTo _current, ACT_ACTIVE, ""]];
    private _key = _keys find _radio;
    for "_i" from 0 to (_keyCount - 1) do {
        _chips pushBack [format [PTT_FORMAT, _i + 1], _key isEqualTo _i, ACT_PTT, _i];
    };
    if (_ready && {_base in BASES_SPEAKER}) then {
        _chips pushBack ["SPEAKER", [_radio] call acre_api_fnc_isRadioSpeaker, ACT_SPEAKER, ""];
    };

    createHashMapFromArray [
        ["id", _radio],
        ["kind", [KIND_LR, KIND_SR] select (_base in SR_BASES)],
        ["name", [getText (configFile >> "CfgWeapons" >> _base >> "displayName"), format ["%1 %2", RACK_WORD, getText (configFile >> "CfgWeapons" >> _base >> "displayName")]] select (_radio in _racks)],
        ["power", _power],
        ["freq", [FREQ_UNKNOWN, format [FREQ_FORMAT, _freq toFixed FREQ_DECIMALS]] select (_freq > 0)],
        ["freqSet", _ready && {_base in (BASES_TUNED + BASES_STATE + BASES_CHANNEL_DATA)}],
        ["channel", _channel],
        ["channelBox", ["", str _number] select (_ready && {_base in BASES_TYPED})],
        ["channelSet", _ready && {_base in BASES_STEPPED}],
        ["channels", _channels],
        ["channelsOnly", false],
        ["volume", _volume],
        ["ear", EARS_FROM_ACRE getOrDefault [[_radio] call acre_api_fnc_getRadioSpatial, RADIO_EAR_BOTH]],
        ["second", ""],
        ["chips", _chips]
    ]
}, []]
