#include "script_component.hpp"
/*
 * Author: YonV
 * Whether a man sits in a seat that opens his vehicle's system (the vehicle
 * tablet): one of the seat words CfgTacbftVehicles gives his vehicle's class
 * (FUNC(vehicleSystemSeats); the mod's list is cTab's, a mission adds its own in
 * tac\bft\vehicles.hpp - user, 2026-12-24: "add a section to config files so
 * people can say what seats a vehicle class gets"). The words:
 *
 *   driver     the driver or pilot
 *   gunner     the main gunner
 *   commander  the commander
 *   copilot    a turret the vehicle marks the co-pilot's (isCopilot)
 *   turret     any other turret seat that is not firing-from-vehicle
 *   front      the front passenger seat: a passenger or firing-from-vehicle
 *              seat in the driver's row, by where the man sits against the
 *              driver (or, with none, the driver's get-in point), whatever
 *              the vehicle files the seat as (user, 2026-12-24: "You want the
 *              person in the front passenger seat to have access"; the
 *              COS_M1301 filed it so the middle seat had it and the front
 *              right did not). Without a driver's row to measure: as the
 *              vehicle files it - a firing-from-vehicle seat whose turret is
 *              the commander's, observer's or co-pilot's
 *              (CREW_FRONT_SEAT_FLAGS); a passenger seat marked a co-driver's
 *              (cargoIsCoDriver, with more than one cargo compartment); any
 *              passenger seat in a vehicle with one compartment and fewer
 *              than CREW_CARGO_SMALL seats (cTab's rule)
 *   ffv        any firing-from-vehicle seat
 *   cargo      any passenger seat
 *
 * cargoIsCoDriver's last value standing for the seats past its end, and eyePos
 * and the get-in memory point giving the seat's row, are not checked in game.
 *
 * Arguments:
 * 0: The man <OBJECT> (optional, default the current unit)
 *
 * Return Value:
 * In a seat with the vehicle's system <BOOL>
 *
 * Example:
 * [player] call tacbft_devices_fnc_crewSeat
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]]];

if (isNull _unit) then {_unit = call CBA_fnc_currentUnit};
private _vehicle = objectParent _unit;
if (isNull _vehicle) exitWith {false};
if ((VEHICLE_TABLET_EXCLUDED findIf {_vehicle isKindOf _x}) >= 0) exitWith {false};
private _seats = [_vehicle] call FUNC(vehicleSystemSeats);
if (_seats isEqualTo []) exitWith {false};

if (_unit isEqualTo driver _vehicle) exitWith {"driver" in _seats};

((fullCrew _vehicle) select {(_x # 0) isEqualTo _unit}) param [0, []] params ["", ["_role", "cargo"], ["_cargoIndex", -1], ["_turretPath", []], ["_personTurret", false]];
private _config = configOf _vehicle;

// IN THE DRIVER'S ROW: true or false by where he sits, nil with nothing to
// measure the row by.
private _fnc_frontRow = {
    private _rowY = if (!isNull driver _vehicle && {driver _vehicle isNotEqualTo _unit}) then {
        (_vehicle worldToModelVisual ASLToAGL eyePos driver _vehicle) # 1
    } else {
        private _point = getText (_config >> "memoryPointsGetInDriver");
        if (_point isEqualTo "") exitWith {nil};
        (_vehicle selectionPosition [_point, "Memory"]) # 1
    };
    if (isNil "_rowY") exitWith {nil};
    abs (((_vehicle worldToModelVisual ASLToAGL eyePos _unit) # 1) - _rowY) <= CREW_FRONT_ROW_M
};

// A PASSENGER SEAT: cargo, or front when it is the co-driver's.
if (_role isEqualTo "cargo") exitWith {
    if ("cargo" in _seats) exitWith {true};
    if !("front" in _seats) exitWith {false};
    private _row = call _fnc_frontRow;
    if (!isNil "_row") exitWith {_row};
    if (count getArray (_config >> "cargoCompartments") > 1) exitWith {
        private _coDriver = getArray (_config >> "cargoIsCoDriver");
        if (_coDriver isEqualTo []) exitWith {false};
        // A config writes it 1 or true; getArray gives a number or a string.
        private _flag = _coDriver select ((_cargoIndex min (count _coDriver - 1)) max 0);
        _flag isEqualTo 1 || {_flag isEqualType "" && {(toLowerANSI _flag) isEqualTo "true"}}
    };
    getNumber (_config >> "transportSoldier") < CREW_CARGO_SMALL
};

// A TURRET SEAT.
private _turret = [_vehicle, _turretPath] call CBA_fnc_getTurret;
if ("copilot" in _seats && {getNumber (_turret >> "isCopilot") > 0}) exitWith {true};
if (_personTurret) exitWith {
    if ("ffv" in _seats) exitWith {true};
    if !("front" in _seats) exitWith {false};
    private _row = call _fnc_frontRow;
    if (!isNil "_row") exitWith {_row};
    _unit isEqualTo commander _vehicle || {(CREW_FRONT_SEAT_FLAGS findIf {getNumber (_turret >> _x) > 0}) >= 0}
};
if (_role isEqualTo "gunner" && {"gunner" in _seats}) exitWith {true};
if ((_role isEqualTo "commander" || {_unit isEqualTo commander _vehicle}) && {"commander" in _seats}) exitWith {true};
"turret" in _seats && {getNumber (_turret >> "isCopilot") <= 0} && {!(_role in ["gunner", "commander"])}
