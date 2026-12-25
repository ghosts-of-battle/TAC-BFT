#include "script_component.hpp"
/*
 * Author: YonV
 * Sets the frequency of the channel a TFAR radio is on, from the radio board's
 * box (FUNC(act)), the way TFAR's own radio screens do it
 * (checked against TFAR's source, D:\Git\task-force-arma-3-radio,
 * handhelds / backpacks fnc_onButtonClick_Enter):
 * - a comma reads as the decimal point
 * - short range 30-512 MHz, long range 30-87 MHz; outside that, a notice
 * - rounded to one decimal and written as TFAR writes it ("43.5", "50"), so
 *   it matches what other players set on TFAR's screens
 * - TFAR_fnc_setSwFrequency [radio class, text]; TFAR_fnc_setLrFrequency
 *   [[radio object, radio id], text] - the long-range radio is one array
 *
 * Arguments:
 * 0: Frequency typed, MHz <STRING>
 * 1: Radio - a class name (short range) or [object, radio id] (long range)
 *    <STRING, ARRAY>
 *
 * Return Value:
 * Set <BOOL>
 *
 * Example:
 * ["152.5", call TFAR_fnc_activeSwRadio] call tacbft_radio_tfar_fnc_setFrequency
 *
 * Public: No
 */

params [["_typed", "", [""]], ["_radio", "", ["", []]]];

private _lr = _radio isEqualType [];
private _mhz = parseNumber ((_typed splitString ",.") joinString ".");
([[SR_FREQ_MIN, SR_FREQ_MAX], [LR_FREQ_MIN, LR_FREQ_MAX]] select _lr) params ["_min", "_max"];
if (_mhz < _min || _mhz > _max) exitWith {
    [APP_TITLE, format [NOT_A_FREQ, _typed, _min, _max]] call EFUNC(notify,notify);
    false
};
private _text = [_mhz toFixed FREQ_SET_DECIMALS, _mhz toFixed 0] select ((round (_mhz * FREQ_ROUND)) mod FREQ_ROUND == 0);

[_radio, _text] call ([TFAR_fnc_setSwFrequency, TFAR_fnc_setLrFrequency] select _lr);
true
