#include "script_component.hpp"
/*
 * Author: YonV
 * The C2 measure an item is linked to, while the link still holds. The item
 * keeps the measure id, and the measure keeps the item id ("item",
 * tacbft_c2_fnc_srvMeasureSave). Both must name each other: drawings come back
 * from the server's profile while C2 can start empty and number from M1 again,
 * so an old item's id can name a new, unrelated measure. A measure saved before
 * it carried "item" is taken at its word.
 *
 * Arguments:
 * 0: Item <HASHMAP>
 *
 * Return Value:
 * The measure id, "" for none <STRING>
 *
 * Example:
 * [_item] call tacbft_draw_fnc_measureOf
 *
 * Public: No
 */

params [["_item", createHashMap, [createHashMap]]];

private _id = _item getOrDefault ["measure", ""];
if (_id isEqualTo "" || {isNil QEFUNC(c2,measureGet)}) exitWith {""};
private _measure = [_id] call OPTFUNC(c2,measureGet);
if (isNil "_measure" || {count _measure isEqualTo 0}) exitWith {""};
private _itemId = _item getOrDefault ["id", ""];
[_id, ""] select ((_measure getOrDefault ["item", _itemId]) isNotEqualTo _itemId)
