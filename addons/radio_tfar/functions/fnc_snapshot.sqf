#include "script_component.hpp"
/*
 * Author: YonV
 * What a saved setup keeps of the TFAR radios carried, short range and long
 * range, the active one of each first: channel, volume, every channel's
 * frequency, ear, second channel with its ear, speaker, and the second
 * channel's volume where this TFAR has one. The encryption code is not kept -
 * it belongs to the side, not to the player.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * [[kind, [value, ...]], ...], the values in the order of KEPT_OFFSETS <ARRAY>
 *
 * Example:
 * [] call tacbft_radio_tfar_fnc_snapshot
 *
 * Public: No
 */

private _out = [];
{
    private _kind = _x;
    private _fnc_settings = [TFAR_fnc_getSwSettings, TFAR_fnc_getLrSettings] select (_kind isEqualTo KIND_LR);
    {
        private _settings = _x call _fnc_settings;
        // A value this TFAR does not have is kept as KEPT_NONE, never nil: the
        // profile cannot hold nil.
        // The frequencies are an array, so the whole is copied before it is kept.
        _out pushBack [_kind, + (KEPT_OFFSETS apply {_settings param [_x, KEPT_NONE]})];
    } forEach ([_kind] call FUNC(radios));
} forEach [KIND_SR, KIND_LR];
_out
