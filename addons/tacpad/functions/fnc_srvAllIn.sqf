#include "script_component.hpp"
/*
 * Author: YonV
 * ALL IN? on the server (user, 2026-12-24: "First answer counts for everyone.
 * We'll have to have some discipline. And it should be like some banner that
 * pops across the pilot's device briefly for a few seconds").
 *
 * - ASKED by a crewman of a vehicle with more than ALL_IN_SEATS_OVER passenger
 *   seats: every player in a passenger seat gets it (FUNC(allInShow)).
 * - ANSWERED by any of them, the first answer only: it comes down from every
 *   passenger, and the vehicle's crew get a popup - the device notification,
 *   timed by the player's notification Duration setting - with the answer and
 *   who gave it.
 *
 * Arguments:
 * 0: Unit asking or answering <OBJECT>
 * 1: Answer - "" to ask, else one of ALL_IN_ANSWERS <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * [player, ""] remoteExecCall ["tacbft_tacpad_fnc_srvAllIn", 2]
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]], ["_answer", "", [""]]];

if (!isServer) exitWith {};
if !([_unit] call EFUNC(common,senderIs)) exitWith {};
private _vehicle = objectParent _unit;
if (isNull _vehicle || {!alive _unit}) exitWith {};
if (([_vehicle] call FUNC(allInSeats)) <= ALL_IN_SEATS_OVER) exitWith {};

private _players = (crew _vehicle) select {isPlayer _x};
private _riders = _players select {([_x] call FUNC(radialSeat)) isEqualTo RADIAL_SEAT_FOOT};
private _crewmen = _players - _riders;
private _asker = _unit in _crewmen;

if (_answer isEqualTo "") exitWith {
    if (!_asker || {_riders isEqualTo []}) exitWith {};
    _vehicle setVariable [QGVAR(allInOpen), true];
    [true] remoteExecCall [QFUNC(allInShow), _riders];
};

if (!(_vehicle getVariable [QGVAR(allInOpen), false]) || _asker) exitWith {};
private _at = ALL_IN_ANSWERS find _answer;
if (_at < 0) exitWith {};
_vehicle setVariable [QGVAR(allInOpen), false];
[false] remoteExecCall [QFUNC(allInShow), _riders];
if (_crewmen isEqualTo []) exitWith {};
[
    ALL_IN_WORDS select _at,
    format ["%1 %2", groupId (group _unit), name _unit],
    [ALL_IN_GOOD, ALL_IN_BAD] select (_at > 0)
] remoteExecCall [QEFUNC(notify,notify), _crewmen];
