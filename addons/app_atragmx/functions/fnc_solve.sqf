#include "script_component.hpp"
/*
 * Author: YonV
 * One firing solution for the weapon in hand (docs/new/DESIGN_OS.md 7.0,
 * O35): ACE ATragMX's own solver (ace_atragmx_fnc_calculate_solution) fed
 * straight from the weapon (tacbft_app_rangecard_fnc_gunData), not from
 * ATragMX's gun profiles - their memory layout is not documented. Air as on
 * ACE's range card (15 C, ACE's zero pressure and humidity); level shot;
 * stability factor 1.5, ATragMX's figure when Advanced Ballistics is off.
 *
 * Not checked: the latitude, read from ace_common_mapLatitude (it only
 * counts when Advanced Ballistics is on).
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Range, m <NUMBER>
 * 2: Wind speed, m/s <NUMBER>
 * 3: Wind from, o'clock (12 = head-on) <NUMBER>
 * 4: Target speed, m/s <NUMBER>
 *
 * Return Value:
 * [gun data, elevation mil, windage mil, lead mil, time of flight s,
 *  remaining velocity m/s]; [] with no weapon <ARRAY>
 *
 * Example:
 * [player, 600, 4, 3, 0] call tacbft_app_atragmx_fnc_solve
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]], ["_range", 0, [0]], ["_wind", 0, [0]], ["_clock", 0, [0]], ["_speed", 0, [0]]];

private _gun = [_unit] call EFUNC(app_rangecard,gunData);
if (count _gun isEqualTo 0 || _range <= 0) exitWith {[]};

([
    _gun get "baseAngle", _gun get "mass", _gun get "bore", _gun get "airFriction", _gun get "mv",
    SOLVE_TEMPERATURE, _gun get "pressure", _gun get "humidity", round (_gun get "mv"),
    [_wind, _wind], _clock, 0, _speed, _range, _gun get "bc", _gun get "dragModel",
    _gun get "atmosphereModel", false, SOLVE_STABILITY, _gun get "twistDir",
    missionNamespace getVariable [ACE_LATITUDE, 0], getDir _unit
] call ace_atragmx_fnc_calculate_solution) params ["_elevation", "_windages", "_lead", "_tof", "_velocity"];

// ATragMX answers elevation and windage in MOA, lead in mils.
[_gun, _elevation * MOA_TO_MIL, (_windages # 0) * MOA_TO_MIL, _lead, _tof, _velocity]
