#include "script_component.hpp"
/*
 * Author: YonV
 * A message came in (tacbft_messaging_fnc_onReceive). When it is the report this
 * machine just sent, its thread is the aircraft's, so the next one goes into it.
 *
 * Arguments:
 * 0: Message <HASHMAP>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_message] call tacbft_flight_fnc_filed
 *
 * Public: No
 */

params [["_message", createHashMap, [createHashMap]]];

GVAR(sent) params ["_vehicle", "_line"];
if (isNull _vehicle || _line isEqualTo "") exitWith {};
if ((_message getOrDefault ["fromUid", ""]) isNotEqualTo getPlayerUID player) exitWith {};
private _said = (createHashMapFromArray (_message getOrDefault ["payload", []])) getOrDefault [TEXT_FIELD, ""];
if (_said isNotEqualTo _line) exitWith {};

GVAR(sent) = [objNull, ""];
private _thread = _message getOrDefault ["threadId", ""];
if ((_vehicle getVariable [QGVAR(thread), ""]) isNotEqualTo _thread) then {
    _vehicle setVariable [QGVAR(thread), _thread, true];
};
