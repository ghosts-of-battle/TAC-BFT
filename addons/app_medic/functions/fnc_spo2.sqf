#include "script_component.hpp"
/*
 * Author: YonV
 * A man's oxygen saturation, in percent, off the loaded medical system: KAT's
 * blood gas (its O2 saturation, 0-1), else ACE's ace_medical_spo2. ACM's own
 * pulse oximeter displays are read in FUNC(readVitals), where the device is
 * named.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 *
 * Return Value:
 * SpO2 in percent, -1 when the system keeps none <NUMBER>
 *
 * Example:
 * [_unit] call tacbft_app_medic_fnc_spo2
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]]];

if (isNull _unit) exitWith {-1};

private _sat = -1;
if (GVAR(system) isEqualTo SYS_KAT) then {
    private _gas = _unit getVariable [KATV_BLOOD_GAS, []];
    if (_gas isEqualType []) then {_sat = _gas param [KAT_GAS_SAT, -1]};
    if !(_sat isEqualType 0) then {_sat = -1};
    if (_sat >= 0) then {_sat = _sat * PERCENT};
} else {
    _sat = _unit getVariable [ACEV_SPO2, -1];
    if !(_sat isEqualType 0) then {_sat = -1};
};

_sat
