#include "script_component.hpp"
/*
 * Author: YonV
 * An aircraft's endurance: the minutes left at the rate it has been burning over
 * the last five minutes. Read every second while the player crews it
 * (FUNC(tick)), so the rate is there when STATE is opened. Kept on this machine.
 *
 * Arguments:
 * 0: Aircraft <OBJECT>
 *
 * Return Value:
 * Minutes, BURN_UNKNOWN while it is measured or the engine is off <NUMBER>
 *
 * Example:
 * [_vehicle] call tacbft_flight_fnc_burn
 *
 * Public: Yes
 */

params [["_vehicle", objNull, [objNull]]];
if (isNull _vehicle || {!isEngineOn _vehicle}) exitWith {
    if (!isNull _vehicle) then {_vehicle setVariable [QGVAR(burn), []]};
    BURN_UNKNOWN
};

private _fuel = fuel _vehicle;
private _now = CBA_missionTime;
private _readings = _vehicle getVariable [QGVAR(burn), []];
if (_readings isNotEqualTo [] && {_fuel > ((_readings select -1) # 1) + BURN_REFILL}) then {_readings = []};
if (_readings isEqualTo [] || {_now - ((_readings select -1) # 0) >= BURN_EVERY}) then {
    _readings pushBack [_now, _fuel];
    if (count _readings > BURN_MAX) then {_readings deleteAt 0};
    _vehicle setVariable [QGVAR(burn), _readings];
};

(_readings # 0) params ["_since", "_from"];
private _burnt = _from - _fuel;
private _for = _now - _since;
if (_burnt < BURN_MIN_FUEL || _for < BURN_MIN_S) exitWith {BURN_UNKNOWN};
_fuel * _for / _burnt / SECONDS_PER_MINUTE
