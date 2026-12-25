#include "script_component.hpp"
/*
 * Author: YonV
 * F1-F4 on the ATAK step the radios (user, 2026-12-24: "make F1, F2 on the
 * ATAK previous radio, next radio, then F3 would be secondary radio,
 * previous, and F4 next"), the two chips over the map (FUNC(chrome)): the
 * radio's channel one back or on, round from the last to the first, by the
 * radio chip's own setter (tacbft_devices_fnc_radioChip). Radio 0 is the first
 * row (TFAR SR, ACRE radio 1), radio 1 the second (TFAR LR, ACRE radio 2).
 * With no TFAR or ACRE, or no such radio carried, it does nothing (user,
 * 2026-12-24: "the radio chips are only visible if TFAR or ACRE are loaded").
 *
 * Arguments:
 * 0: Radio, 0 first or 1 second <NUMBER>
 * 1: Step, -1 back or 1 on <NUMBER>
 *
 * Return Value:
 * Stepped <BOOL>
 *
 * Example:
 * [0, 1] call tacbft_atak_fnc_radioStep
 *
 * Public: No
 */

params [["_radio", 0, [0]], ["_step", 1, [0]]];

if (isNil QEFUNC(devices,netChannels)) exitWith {false};
(([] call EFUNC(devices,netChannels)) param [_radio, []]) params ["", "", ["_chips", [], [[]]]];
private _count = count _chips;
if (_count < 1) exitWith {false};
private _lit = (_chips findIf {_x # 1}) max 0;
[_radio, ((_lit + _step + _count) mod _count) + 1] call EFUNC(devices,radioChip)
