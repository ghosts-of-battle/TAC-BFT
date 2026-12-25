#include "script_component.hpp"
/*
 * Author: YonV
 * The frequency an ACRE radio is on now. ACRE's public API has no frequency
 * getter, and its preset getter gives the preset, not what the radio was set
 * to; this is the radio's own current channel data (ACRE2 source:
 * acre_sys_data_fnc_dataEvent "getCurrentChannelData", field FREQ_FIELD, which
 * every radio fills; ACRE marks the function Public: No).
 *
 * Arguments:
 * 0: Radio id <STRING>
 *
 * Return Value:
 * MHz, FREQ_NONE when the radio gives none <NUMBER>
 *
 * Example:
 * ["ACRE_PRC152_ID_1"] call tacbft_radio_acre_fnc_frequency
 *
 * Public: No
 */

params [["_radio", "", [""]]];

private _data = [_radio, "getCurrentChannelData"] call acre_sys_data_fnc_dataEvent;
if (isNil "_data" || {!(_data isEqualType locationNull)}) exitWith {FREQ_NONE};
private _freq = _data getVariable FREQ_FIELD;
if (isNil "_freq" || {!(_freq isEqualType 0)}) exitWith {FREQ_NONE};
_freq
