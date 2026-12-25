#include "script_component.hpp"
/*
 * Author: YonV
 * Puts a saved setup (FUNC(snapshot)) on the TFAR radios carried: the first
 * saved short-range radio on the active one, the next on the next, and the
 * same for long range. The encryption code and the power stay as they are.
 *
 * The whole settings array goes back at once, as TFAR's own copy does
 * (TFAR_fnc_copySettings), but the speaker: its setter also marks the player
 * as a man with a speaker on, so that one goes through the setter. A radio
 * with no second channel gets none.
 *
 * Arguments:
 * 0: Snapshot <ARRAY>
 * 1: RADIO_PART_ALL, KIND_SR or KIND_LR <STRING>
 *
 * Return Value:
 * Radios set <NUMBER>
 *
 * Example:
 * [_snapshot, "SR"] call tacbft_radio_tfar_fnc_restore
 *
 * Public: No
 */

params [["_snapshot", [], [[]]], ["_part", RADIO_PART_ALL, [""]]];

private _count = 0;
{
    private _kind = _x;
    if !(_part in [RADIO_PART_ALL, _kind]) then {continue};
    private _lr = _kind isEqualTo KIND_LR;
    private _saved = _snapshot select {(_x select 0) isEqualTo _kind};
    {
        private _radio = _x;
        if (_forEachIndex >= count _saved) exitWith {};
        private _values = + ((_saved select _forEachIndex) select 1);
        private _settings = + (_radio call ([TFAR_fnc_getSwSettings, TFAR_fnc_getLrSettings] select _lr));
        {
            private _value = _values param [_forEachIndex, KEPT_NONE];
            if (_x isNotEqualTo OFFSET_SPEAKER && _value isNotEqualTo KEPT_NONE) then {_settings set [_x, _value]};
        } forEach KEPT_OFFSETS;
        if (!_lr && {getNumber (configFile >> "CfgWeapons" >> _radio >> SECOND_CFG) <= 0}) then {
            _settings set [OFFSET_SECOND, SECOND_NONE];
        };
        [_radio, _settings] call ([TFAR_fnc_setSwSettings, TFAR_fnc_setLrSettings] select _lr);

        private _speaker = _values param [KEPT_OFFSETS find OFFSET_SPEAKER, KEPT_NONE];
        if (_speaker isEqualType true && {_speaker isNotEqualTo (_radio call ([TFAR_fnc_getSwSpeakers, TFAR_fnc_getLrSpeakers] select _lr))}) then {
            _radio call ([TFAR_fnc_setSwSpeakers, TFAR_fnc_setLrSpeakers] select _lr);
        };
        _count = _count + 1;
    } forEach ([_kind] call FUNC(radios));
} forEach [KIND_SR, KIND_LR];
_count
