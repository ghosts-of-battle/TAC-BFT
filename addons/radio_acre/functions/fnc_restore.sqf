#include "script_component.hpp"
/*
 * Author: YonV
 * Puts a saved setup (FUNC(snapshot)) on the ACRE radios carried. Each saved
 * radio goes to the first carried one of its type not set yet; one with no
 * match is left out, and a carried radio the setup does not know keeps its
 * settings and goes after the others on the keys.
 *
 * The frequency is set only where it differs from the channel's own, so a
 * setup made on the mission's channels leaves them as they are.
 *
 * Arguments:
 * 0: Snapshot <ARRAY>
 *
 * Return Value:
 * Radios set <NUMBER>
 *
 * Example:
 * [_snapshot, "all"] call tacbft_radio_acre_fnc_restore
 *
 * Public: No
 */

params [["_snapshot", [], [[]]]];

private _left = + ([] call acre_api_fnc_getCurrentRadioList);
private _keyed = [];
private _active = "";
{
    _x params ["_base", "_key", "_isActive", "_channel", "_freq", "_volume", "_ear", "_speaker"];
    private _i = _left findIf {([_x] call acre_api_fnc_getBaseRadio) isEqualTo _base};
    if (_i < 0) then {continue};
    private _radio = _left deleteAt _i;

    if (_channel > 0) then {[_radio, _channel] call acre_api_fnc_setRadioChannel};
    if (_freq > 0 && {_base in (BASES_TUNED + BASES_STATE + BASES_CHANNEL_DATA)} && {abs (([_radio] call FUNC(frequency)) - _freq) > FREQ_SAME}) then {
        [_freq toFixed FREQ_SET_DECIMALS, _radio] call FUNC(setFrequency);
    };
    [_radio, _volume] call acre_api_fnc_setRadioVolume;
    [_radio, _ear] call acre_api_fnc_setRadioSpatial;
    if (_base in BASES_SPEAKER) then {[_radio, _speaker] call acre_api_fnc_setRadioSpeaker};
    if (_isActive) then {_active = _radio};
    _keyed pushBack [_key, _radio];
} forEach _snapshot;

if (_keyed isEqualTo []) exitWith {0};
_keyed sort true;
[(_keyed apply {_x select 1}) + _left] call acre_api_fnc_setMultiPushToTalkAssignment;
if (_active isNotEqualTo "") then {[_active] call acre_api_fnc_setCurrentRadio};
count _keyed
