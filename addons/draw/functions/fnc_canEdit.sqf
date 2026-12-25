#include "script_component.hpp"
/*
 * Author: YonV
 * Who may change, move or delete an item (DESIGN_BFT_UI.md section 14, "Who
 * may edit"): its owner and admins always; anyone of its side unless
 * the item is LOCKED (user, 2026-12-20: "can every one").
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Item <HASHMAP>
 *
 * Return Value:
 * May edit <BOOL>
 *
 * Example:
 * [player, _item] call tacbft_draw_fnc_canEdit
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]], ["_item", createHashMap, [createHashMap]]];

if (isNull _unit || {count _item isEqualTo 0}) exitWith {false};
if ((_item getOrDefault ["channel", ""]) isEqualTo CHANNEL_MINE) exitWith {true};
if (((_item getOrDefault ["by", []]) param [0, ""]) isEqualTo getPlayerUID _unit) exitWith {true};
if (([_unit] call EFUNC(bft,isAdmin)) isEqualTo true) exitWith {true};
if (_item getOrDefault ["locked", false]) exitWith {false};
(_item getOrDefault ["side", sideUnknown]) isEqualTo side group _unit
