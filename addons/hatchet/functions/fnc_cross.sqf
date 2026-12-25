#include "script_component.hpp"
/*
 * Author: YonV
 * A message for this player came in (tacbft_messaging_elsewhere). In a Hatchet
 * cockpit it goes to the JVMF page: what is said in the aircraft's taskings, or
 * every message (the setting). What the crew itself sent stays out of it. FLASH
 * traffic is an advisory as well, whether it crosses or not.
 *
 * Arguments:
 * 0: The message <HASHMAP>
 * 1: Its thread's row in the index <HASHMAP>
 *
 * Return Value:
 * It is in the cockpit and needs no pop-up on the screen <BOOL>
 *
 * Example:
 * [_message, _entry] call tacbft_hatchet_fnc_cross
 *
 * Public: No
 */

params [["_message", createHashMap, [createHashMap]], ["_entry", createHashMap, [createHashMap]]];

private _vehicle = [] call FUNC(aircraft);
if (isNull _vehicle) exitWith {false};
private _crew = ((crew _vehicle) select {isPlayer _x}) apply {getPlayerUID _x};
if ((_message getOrDefault ["fromUid", ""]) in _crew) exitWith {false};

private _card = _message getOrDefault ["templateId", ""];
if ((_message getOrDefault ["priority", ""]) isEqualTo PRIORITY_FLASH) then {
    private _short = ([_card] call EFUNC(messaging,template)) getOrDefault ["short", "MSG"];
    [_vehicle, format ["FLASH %1", toUpper _short]] call FUNC(advise);
};
if (GVAR(crosses) isNotEqualTo CROSS_ALL && {!((_entry getOrDefault ["templateId", ""]) in AIR_CARDS)}) exitWith {false};

private _values = createHashMapFromArray (_message getOrDefault ["payload", []]);
[
    _vehicle,
    _message getOrDefault ["id", ""],
    _entry getOrDefault ["threadId", ""],
    _message getOrDefault ["fromCallsign", ""],
    [_card, _values] call FUNC(cardLines),
    [createHashMap, _card, _values] call EFUNC(flight,points)
] call FUNC(give);
!GVAR(alsoDevice)
