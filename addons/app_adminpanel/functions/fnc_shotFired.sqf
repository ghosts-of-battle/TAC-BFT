#include "script_component.hpp"
/*
 * Author: YonV
 * THE SHOT LOG, while the server has it on: counts what this player fires,
 * by weapon, for FUNC(shotsSend).
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Weapon <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * _this call tacbft_app_adminpanel_fnc_shotFired
 *
 * Public: No
 */

params ["_unit", "_weapon"];

if (_unit isNotEqualTo player || {!(missionNamespace getVariable [QGVAR(shotLog), false])}) exitWith {};
GVAR(shots) set [_weapon, (GVAR(shots) getOrDefault [_weapon, 0]) + 1];
