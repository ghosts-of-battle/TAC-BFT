#include "script_component.hpp"
/*
 * Author: YonV
 * The ballistic data of a unit's primary weapon, read the way ACE's range card
 * reads it (ace_rangecard_fnc_updateClassNames and fnc_updateRangeCard): the
 * first bullet magazine loaded, ACE's ammo and weapon tables
 * (ace_advanced_ballistics), the scope's zero and bore height (ace_scopes),
 * the muzzle velocity (barrel length when Advanced Ballistics counts it, else
 * the weapon's or the magazine's initSpeed) and the scope base angle from
 * ACE's extension. Shared with ATragMX (tacbft_app_atragmx).
 *
 * Arguments:
 * 0: Unit <OBJECT>
 *
 * Return Value:
 * The data <HASHMAP>; empty when the unit has no primary weapon with a bullet
 * magazine loaded
 *
 * Example:
 * [player] call tacbft_app_rangecard_fnc_gunData
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]]];

private _weapon = primaryWeapon _unit;
if (_weapon isEqualTo "") exitWith {createHashMap};
private _magazine = "";
private _ammo = "";
{
    private _class = getText (configFile >> "CfgMagazines" >> _x >> "ammo");
    if (_class isKindOf "BulletBase") exitWith {
        _magazine = _x;
        _ammo = _class;
    };
} forEach (primaryWeaponMagazine _unit);
if (_magazine isEqualTo "") exitWith {createHashMap};

private _ammoConfig = _ammo call ace_advanced_ballistics_fnc_readAmmoDataFromConfig;
private _weaponConfig = _weapon call ace_advanced_ballistics_fnc_readWeaponDataFromConfig;
_ammoConfig params ["_airFriction", "_caliber", "", "_mass", "_transonic", "_dragModel", "_bcs", "", "_atmosphereModel", "", "_mvTable", "_barrelTable"];
_weaponConfig params ["", "_twistDir", "_barrelLength"];
private _bc = _bcs param [0, 0];
private _ab = (missionNamespace getVariable [ACE_AB_ENABLED, false]) && _bc isNotEqualTo 0;

private _mv = 0;
if (_ab && {missionNamespace getVariable [ACE_AB_BARREL, false]} && _barrelLength > 0) then {
    _mv = [_barrelLength, _mvTable, _barrelTable, 0] call ace_advanced_ballistics_fnc_calculateBarrelLengthVelocityShift;
};
if (_mv isEqualTo 0) then {
    private _coef = getNumber (configFile >> "CfgWeapons" >> _weapon >> "initSpeed");
    _mv = [getNumber (configFile >> "CfgMagazines" >> _magazine >> "initSpeed"), _coef] select (_coef > 0);
    if (_coef < 0) then {_mv = _mv * -_coef};
};

// No zero (ACE's simplified zeroing unadjusted, a vehicle's gun): the solver
// gives NaN for 0 m (user, 2026-12-24: errors in the RPT), so ZERO_FALLBACK.
private _zero = [_unit] call ace_scopes_fnc_getCurrentZeroRange;
if (_zero <= 0) then {_zero = ZERO_FALLBACK};
private _bore = [_unit, 0] call ace_scopes_fnc_getBoreHeight;
private _temperature = missionNamespace getVariable [ACE_ZERO_TEMPERATURE, STD_TEMPERATURE];
private _pressure = missionNamespace getVariable [ACE_ZERO_PRESSURE, STD_PRESSURE];
private _humidity = missionNamespace getVariable [ACE_ZERO_HUMIDITY, STD_HUMIDITY];
private _baseAngle = parseNumber ((if (_ab) then {
    "ace" callExtension ["ballistics:zero_advanced", [_zero, _mv, _bore, _temperature, _pressure, _humidity, _bc, _dragModel, _atmosphereModel]]
} else {
    "ace" callExtension ["ballistics:zero_vanilla", [_zero, _mv, _airFriction, _bore]]
}) select 0);
if !(finite _baseAngle) exitWith {createHashMap};

createHashMapFromArray [
    ["weapon", _weapon],
    ["name", getText (configFile >> "CfgWeapons" >> _weapon >> "displayName")],
    ["magazine", _magazine],
    ["ammo", _ammo],
    ["zero", _zero],
    ["bore", _bore],
    ["mv", _mv],
    ["airFriction", _airFriction],
    ["bc", _bc],
    ["dragModel", _dragModel],
    ["atmosphereModel", _atmosphereModel],
    ["transonic", _transonic],
    ["mass", _mass],
    ["caliber", _caliber],
    ["twistDir", _twistDir],
    ["ab", _ab],
    ["pressure", _pressure],
    ["humidity", _humidity],
    ["baseAngle", _baseAngle]
]
