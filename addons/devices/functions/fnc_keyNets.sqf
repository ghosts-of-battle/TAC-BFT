#include "script_component.hpp"
/*
 * Author: YonV
 * What the number keys do while a radio modifier is held, for the key labels
 * (user, 2026-12-12): nets or channels 1-8. The modifiers are the player's own
 * binds for SELECT NET and MUTE NET - Ctrl and Ctrl + Shift by default:
 *
 *              SELECT NET           MUTE NET
 *   TFAR, ACRE first radio's chips  second radio's chips (FUNC(netChannels))
 *   TAC-VOIP   the net's name       mute or unmute that net
 *
 * Arguments:
 * None
 *
 * Return Value:
 * The eight words, or [] with no radio modifier held <ARRAY> of <STRING>
 *
 * Example:
 * [] call tacbft_devices_fnc_keyNets
 *
 * Public: No
 */

if !(true in GVAR(modsHeld)) exitWith {[]};
private _fnc_mods = {
    params ["_action"];
    private _bind = [TACBFT_CATEGORY, format ["%1_1", _action]] call CBA_fnc_getKeybind;
    if (isNil "_bind") exitWith {[]};
    (_bind param [5, [0, []]]) param [1, []]
};
private _which = [[QGVAR(netSelect)] call _fnc_mods, [QGVAR(netMute)] call _fnc_mods] find GVAR(modsHeld);
if (_which < 0) exitWith {[]};
private _second = _which isEqualTo 1;

// TFAR and ACRE: the chips of the first radio's row, the second modifier the
// second row's (FUNC(netChannels); user, 2026-12-20). The channel's name only:
// with the radio's name first a narrow key strip showed "PRC 152" on every
// key (user, 2026-12-24: "next to F1, F2, F3, F4, it said PRC 152 over and
// over again"); the modifier held already says which radio.
private _fnc_row = {
    (([] call FUNC(netChannels)) param [parseNumber _second, []]) params ["", "", ["_chips", []]];
    (_chips select [0, NET_SELECT_KEYS]) apply {_x # 0}
};
switch ([] call EFUNC(common,netSystem)) do {
    case NET_SYSTEM_TFAR;
    case NET_SYSTEM_ACRE: {[] call _fnc_row};
    case NET_SYSTEM_VOICE: {
        private _numbers = [];
        for "_i" from 1 to NET_SELECT_KEYS do {_numbers pushBack _i};
        _numbers apply {
            ([_x] call FUNC(netChip)) params ["", ["_name", ""], "", "", "", "", ["_muted", false]];
            if (_name isEqualTo "" || !_second) then {_name} else {format [KEY_NETS_MUTE select _muted, _name]}
        }
    };
    default {[]};
}
