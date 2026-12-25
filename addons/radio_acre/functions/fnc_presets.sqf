#include "script_component.hpp"
/*
 * Author: YonV
 * Every machine, once the settings are in: the default (the mission's
 * radio.hpp, tacbft_common_fnc_radioPlan's first entry) as ACRE's own preset, so every
 * radio of those types is made with its channels' names, frequencies and power
 * - ACRE's way (copyPreset, setPresetChannelField, setPreset). A presave applied
 * later on the RADIO app is put on the radios carried by FUNC(planSet).
 *
 * Only the radio types that name their channels (CHANNEL_LABELS); ACRE maps
 * "label" to each one's own field.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Radio types set <NUMBER>
 *
 * Example:
 * [] call tacbft_radio_acre_fnc_presets
 *
 * Public: No
 */

private _layout = ([] call EFUNC(common,radioPlan)) param [0, []];
if (_layout isEqualTo []) exitWith {0};

private _set = 0;
{
    private _base = _x;
    private _short = [_base] call EFUNC(common,radioShort);
    private _at = (_layout # 2) findIf {(_x # 0) in [_base, _short]};
    if (_at < 0) then {continue};
    private _channels = ((_layout # 2) # _at) # 5;
    if (_channels isEqualTo []) then {continue};
    if !([_base, PRESET_FROM, PRESET_NAME] call acre_api_fnc_copyPreset) then {continue};
    {
        _x params ["_number", "_name", "_tx", "_rx", "_power"];
        if (_name isNotEqualTo "") then {[_base, PRESET_NAME, _number, "label", _name] call acre_api_fnc_setPresetChannelField};
        if (_tx > 0) then {[_base, PRESET_NAME, _number, "frequencyTX", _tx] call acre_api_fnc_setPresetChannelField};
        if (_rx > 0) then {[_base, PRESET_NAME, _number, "frequencyRX", _rx] call acre_api_fnc_setPresetChannelField};
        if (_power > 0) then {[_base, PRESET_NAME, _number, "power", _power] call acre_api_fnc_setPresetChannelField};
    } forEach _channels;
    [_base, PRESET_NAME] call acre_api_fnc_setPreset;
    _set = _set + 1;
} forEach keys CHANNEL_LABELS;
if (_set > 0) then {INFO_2("layout %1 is ACRE's preset for %2 radio type(s)",_layout # 1,_set)};
_set
