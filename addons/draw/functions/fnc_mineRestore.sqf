#include "script_component.hpp"
/*
 * Author: YonV
 * MY MAP: puts one item back exactly as it was, by its own id, for UNDO and
 * REDO (FUNC(undo)) - no new id, no new stamps, nothing on the undo list.
 * [] takes it off.
 *
 * Arguments:
 * 0: Item id <STRING>
 * 1: The item, [] to take it off <HASHMAP, ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_id, _before] call tacbft_draw_fnc_mineRestore
 *
 * Public: No
 */

params [["_id", "", [""]], ["_item", [], [createHashMap, []]]];

if (_id isEqualTo "") exitWith {};
if (_item isEqualTo []) then {
    GVAR(mine) deleteAt _id;
} else {
    GVAR(mine) set [_id, _item];
};
profileNamespace setVariable [[STORE_KEY_MINE] call FUNC(missionKey), (values GVAR(mine)) apply {_x toArray false}];
saveProfileNamespace;
GVAR(mineSerial) = GVAR(mineSerial) + 1;
