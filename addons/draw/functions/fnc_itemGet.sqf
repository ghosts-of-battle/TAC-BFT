#include "script_component.hpp"
/*
 * Author: YonV
 * One item this player sees, by id (FUNC(items)).
 *
 * Arguments:
 * 0: Item id <STRING>
 *
 * Return Value:
 * Item, an empty hashmap for none <HASHMAP>
 *
 * Example:
 * ["D12"] call tacbft_draw_fnc_itemGet
 *
 * Public: No
 */

params [["_id", "", [""]]];

private _list = [] call FUNC(items);
_list param [_list findIf {(_x getOrDefault ["id", ""]) isEqualTo _id}, createHashMap]
