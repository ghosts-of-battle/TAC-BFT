#include "script_component.hpp"
/*
 * Author: YonV
 * A man's respiration rate, breaths a minute, off the loaded medical system:
 * ACM's ACM_breathing_RespirationRate or KAT's kat_breathing_breathRate. ACE
 * medical alone keeps no breathing.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 *
 * Return Value:
 * Breaths a minute, -1 when the system keeps none <NUMBER>
 *
 * Example:
 * [_unit] call tacbft_app_medic_fnc_respRate
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]]];

if (isNull _unit) exitWith {-1};

private _var = switch (GVAR(system)) do {
    case SYS_ACM: {ACMV_RESP_RATE};
    case SYS_KAT: {KATV_BREATH_RATE};
    default {""};
};
if (_var isEqualTo "") exitWith {-1};

private _rate = _unit getVariable _var;
if (isNil "_rate" || {!(_rate isEqualType 0)}) exitWith {-1};
_rate max 0
