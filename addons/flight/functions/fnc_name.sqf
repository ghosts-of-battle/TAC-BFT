#include "script_component.hpp"
/*
 * Author: YonV
 * An aircraft's call sign: its crew's group, or its type when nobody is in it.
 *
 * Arguments:
 * 0: Aircraft <OBJECT>
 *
 * Return Value:
 * 0: Call sign <STRING>
 * 1: Type <STRING>
 *
 * Example:
 * ([_vehicle] call tacbft_flight_fnc_name) params ["_callsign", "_type"]
 *
 * Public: Yes
 */

params [["_vehicle", objNull, [objNull]]];
if (isNull _vehicle) exitWith {["", ""]};

private _type = toUpper getText (configOf _vehicle >> "displayName");
private _lead = [_vehicle] call FUNC(crewLead);
if (isNull _lead) then {_lead = effectiveCommander _vehicle};
private _callsign = if (isNull group _lead) then {""} else {toUpper groupId group _lead};
[[_callsign, _type] select (_callsign isEqualTo ""), _type]
