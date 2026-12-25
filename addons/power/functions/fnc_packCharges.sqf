#include "script_component.hpp"
/*
 * Author: YonV
 * The charges left in every charging pack the player carries.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Charges <NUMBER>
 *
 * Example:
 * [] call tacbft_power_fnc_packCharges
 *
 * Public: No
 */

if (isNull player) exitWith {0};
private _charges = 0;
{
    _x params ["_class", "_count"];
    if (_class isEqualTo PACK_CLASS) then {_charges = _charges + _count};
} forEach (magazinesAmmo player);
_charges
