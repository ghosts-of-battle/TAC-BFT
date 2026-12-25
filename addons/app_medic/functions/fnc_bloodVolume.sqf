#include "script_component.hpp"
/*
 * Author: YonV
 * A man's blood volume in litres. KAT keeps its own (kat_circulation_bodyFluid,
 * ml) but does not publish it, so it is read for a local man only; everywhere
 * else, and under ACE and ACM, ACE's published ace_medical_bloodVolume.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 *
 * Return Value:
 * Litres <NUMBER>
 *
 * Example:
 * [_unit] call tacbft_app_medic_fnc_bloodVolume
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]]];

if (isNull _unit) exitWith {0};

private _ml = -1;
if (GVAR(system) isEqualTo SYS_KAT && {local _unit}) then {
    private _fluid = _unit getVariable [KATV_BODY_FLUID, []];
    if (_fluid isEqualType []) then {_ml = _fluid param [KAT_FLUID_BLOOD, -1]};
    if !(_ml isEqualType 0) then {_ml = -1};
};
if (_ml >= 0) exitWith {_ml / ML_PER_L};

_unit getVariable [ACEV_BLOOD_VOLUME, BLOOD_VOLUME_FULL]
