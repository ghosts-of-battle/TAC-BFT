#include "script_component.hpp"
/*
 * Author: YonV
 * The symbol type of a sampled track - the CfgMarkers suffix after the
 * affiliation letter (inf, motor_inf, armor, air, plane, uav, naval, art).
 * A man takes his group's chosen icon.
 *
 * Arguments:
 * 0: Unit or vehicle <OBJECT>
 *
 * Return Value:
 * Type <STRING>
 *
 * Example:
 * [vehicle player] call tacbft_bft_fnc_trackType
 *
 * Public: No
 */

params [["_object", objNull, [objNull]]];

if (isNull _object) exitWith {TYPE_FALLBACK};
if (_object isKindOf "CAManBase") exitWith {(group _object) getVariable [QGVAR(type), "inf"]};
if (unitIsUAV _object) exitWith {"uav"};
if (_object isKindOf "Plane") exitWith {"plane"};
if (_object isKindOf "Helicopter") exitWith {"air"};
if (_object isKindOf "Ship") exitWith {"naval"};
if (getNumber (configOf _object >> "artilleryScanner") > 0) exitWith {"art"};
if (_object isKindOf "Tank") exitWith {"armor"};
if (_object isKindOf "Wheeled_APC_F") exitWith {"mech_inf"};
if (_object isKindOf "Car") exitWith {"motor_inf"};
TYPE_FALLBACK
