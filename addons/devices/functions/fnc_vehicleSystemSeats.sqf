#include "script_component.hpp"
/*
 * Author: YonV
 * The seats of a vehicle that open its system (the vehicle tablet): the
 * seats[] of the closest class in CfgTacbftVehicles, the mission's
 * (tac\bft\vehicles.hpp) before the mod's at each class, from the vehicle's
 * own class up through its parents. [] when no class names it or it sets
 * none. Kept per vehicle class.
 *
 * Arguments:
 * 0: The vehicle <OBJECT>
 *
 * Return Value:
 * Seat words, e.g. ["driver", "copilot"] <ARRAY>
 *
 * Example:
 * [vehicle player] call tacbft_devices_fnc_vehicleSystemSeats
 *
 * Public: No
 */

params [["_vehicle", objNull, [objNull]]];

if (isNull _vehicle) exitWith {[]};
private _type = typeOf _vehicle;
if (_type in GVAR(systemSeats)) exitWith {GVAR(systemSeats) get _type};

private _seats = [];
private _class = configOf _vehicle;
while {isClass _class} do {
    private _name = configName _class;
    private _entry = [missionConfigFile >> CFG_TACBFT_VEHICLES >> _name, configFile >> CFG_TACBFT_VEHICLES >> _name] select {isClass _x};
    if (_entry isNotEqualTo []) exitWith {
        _seats = (getArray ((_entry # 0) >> "seats")) apply {toLowerANSI _x};
    };
    _class = inheritsFrom _class;
};

GVAR(systemSeats) set [_type, _seats];
_seats
