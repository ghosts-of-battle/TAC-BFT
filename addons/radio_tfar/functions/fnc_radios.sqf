#include "script_component.hpp"
/*
 * Author: YonV
 * The TFAR radios the player can work, the active one first: every short-range
 * radio he carries (a class name), or every long-range one - his backpack's
 * and his seat's (an array [object, radio id]).
 *
 * Arguments:
 * 0: KIND_SR or KIND_LR <STRING>
 *
 * Return Value:
 * Radios <ARRAY>
 *
 * Example:
 * ["SR"] call tacbft_radio_tfar_fnc_radios
 *
 * Public: No
 */

params [["_kind", KIND_SR, [""]]];

if (isNil "TFAR_currentUnit" || {isNull TFAR_currentUnit}) exitWith {[]};

private _active = "";
private _radios = [];
if (_kind isEqualTo KIND_LR) then {
    _active = [call TFAR_fnc_activeLrRadio] param [0, [], [[]]];
    _radios = (TFAR_currentUnit call TFAR_fnc_lrRadiosList) select {_x isEqualType [] && {count _x >= LR_RADIO_PARTS} && {!isNull (_x select 0)}};
} else {
    // A radio TFAR has not given its own number yet has no settings to show.
    _active = [call TFAR_fnc_activeSwRadio] param [0, "", [""]];
    _radios = (TFAR_currentUnit call TFAR_fnc_radiosList) select {!(_x call TFAR_fnc_isPrototypeRadio)};
};
if (_active in _radios) then {_radios = [_active] + (_radios - [_active])};
_radios
