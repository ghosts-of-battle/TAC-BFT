#include "script_component.hpp"
/*
 * Author: YonV
 * The range card of a unit's primary weapon (docs/new/DESIGN_OS.md 7.0, O35):
 * ACE's own range-card solver (ace_rangecard_fnc_calculateRangeCard) with the
 * figures ACE's range card gives it - 15 C, ACE's zero pressure and humidity,
 * a 4 m/s crosswind, a 1 m/s target - one row every CARD_STEP metres from
 * CARD_START out to CARD_END or where the bullet gives out. Kept per weapon,
 * ammo, zero and bore height (GVAR(cards)).
 *
 * Arguments:
 * 0: Unit <OBJECT>
 *
 * Return Value:
 * [gun data (FUNC(gunData)), [[range, elevation, windage, lead], ...]]; the
 * figures are ACE's strings, in mils (MRAD). [] with no weapon <ARRAY>
 *
 * Example:
 * [player] call tacbft_app_rangecard_fnc_card
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]]];

private _gun = [_unit] call FUNC(gunData);
if (count _gun isEqualTo 0) exitWith {[]};
private _key = str [_gun get "weapon", _gun get "ammo", _gun get "zero", _gun get "bore", _gun get "mv", _gun get "ab"];
private _cached = GVAR(cards) getOrDefault [_key, []];
if (_cached isNotEqualTo []) exitWith {[_gun, _cached]};

([
    _gun get "baseAngle", _gun get "bore", _gun get "airFriction", _gun get "mv",
    CARD_TEMPERATURE, _gun get "pressure", _gun get "humidity", CARD_SIM_STEPS,
    CARD_WIND, CARD_TARGET_SPEED, CARD_END, _gun get "bc", _gun get "dragModel",
    _gun get "atmosphereModel", _gun get "transonic", _gun get "ab"
] call ace_rangecard_fnc_calculateRangeCard) params ["", "_elevations", "_windages", "_leads"];

private _rows = [];
{
    _rows pushBack [CARD_START + _forEachIndex * CARD_STEP, _x, _windages param [_forEachIndex, ""], _leads param [_forEachIndex, ""]];
} forEach _elevations;
GVAR(cards) set [_key, _rows];
[_gun, _rows]
