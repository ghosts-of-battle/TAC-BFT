#include "script_component.hpp"
/*
 * Author: YonV
 * INF AMMO: the round just fired goes back in, and with ACE the barrel stays
 * cool.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Weapon <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * _this call tacbft_app_adminpanel_fnc_ammoFired
 *
 * Public: No
 */

params ["_unit", "_weapon"];

_unit setAmmo [_weapon, (_unit ammo _weapon) + 1];
_unit setVariable [format ["ace_overheating_%1_temp", _weapon], 0];
