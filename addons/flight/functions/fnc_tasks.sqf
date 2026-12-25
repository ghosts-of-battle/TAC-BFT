#include "script_component.hpp"
/*
 * Author: YonV
 * The open taskings an aircraft has, newest first: the air cards (AIR_CARDS)
 * sent to its crew's group or to the player, or taken by him. Read off the
 * player's own message index; nothing is asked of the server.
 *
 * Arguments:
 * 0: Aircraft <OBJECT>
 *
 * Return Value:
 * Index rows <ARRAY of HASHMAPs>
 *
 * Example:
 * [_vehicle] call tacbft_flight_fnc_tasks
 *
 * Public: Yes
 */

params [["_vehicle", objNull, [objNull]]];
if (isNull _vehicle) exitWith {[]};

private _uid = getPlayerUID player;
private _boxes = [format ["P:%1", _uid]];
{_boxes pushBackUnique format ["G:%1", groupId group _x]} forEach crew _vehicle;

private _seen = [];
private _keyed = [];
{
    if !(_x isEqualType createHashMap) then {continue};
    private _thread = _x getOrDefault ["threadId", ""];
    if (_thread in _seen || {!((_x getOrDefault ["templateId", ""]) in AIR_CARDS)} || {!((_x getOrDefault ["status", ""]) in AIR_OPEN_STATES)}) then {continue};
    if !((_x getOrDefault ["boxId", ""]) in _boxes || {(_x getOrDefault ["claimedBy", ""]) isEqualTo _uid}) then {continue};
    _seen pushBack _thread;
    _keyed pushBack [_x getOrDefault ["lastActivity", 0], _forEachIndex];
} forEach EGVAR(messaging,index);
_keyed sort false;
_keyed apply {EGVAR(messaging,index) select (_x # 1)}
