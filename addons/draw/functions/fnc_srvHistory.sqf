#include "script_component.hpp"
/*
 * Author: YonV
 * Server: one of a player's changes to the shared drawings, kept for UNDO
 * (user, 2026-12-24: undo and redo whole shapes). The item before and after
 * - the very records in the store, [] for none - on the player's undo list
 * (UNDO_MAX at most); his redo list is emptied. His machine is told, so its
 * own list keeps the order of his changes, MY MAP's among them
 * (FUNC(undoPush)).
 *
 * Arguments:
 * 0: The player <OBJECT>
 * 1: Item id <STRING>
 * 2: Before, [] for a new item <HASHMAP, ARRAY>
 * 3: After, [] for a deleted one <HASHMAP, ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_unit, _id, _old, _item] call tacbft_draw_fnc_srvHistory
 *
 * Public: No
 */

params ["_unit", "_id", "_before", "_after"];

if (!isServer || {isNull _unit}) exitWith {};

private _lists = GVAR(history) getOrDefault [getPlayerUID _unit, [[], []], true];
_lists params ["_undo"];
_undo pushBack [_id, _before, _after];
if (count _undo > UNDO_MAX) then {_undo deleteAt 0};
_lists set [1, []];

[[UNDO_SERVER]] remoteExecCall [QFUNC(undoPush), _unit];
