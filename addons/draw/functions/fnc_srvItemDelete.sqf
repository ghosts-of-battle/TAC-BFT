#include "script_component.hpp"
/*
 * Author: YonV
 * Server: deletes an item (the Delete key over one's own item), and its C2
 * measure with it. Needs FUNC(canEdit).
 *
 * Arguments:
 * 0: Who sent it <OBJECT>
 * 1: Item id <STRING>
 *
 * Return Value:
 * Deleted <BOOL>
 *
 * Example:
 * [player, "D12"] remoteExecCall ["tacbft_draw_fnc_srvItemDelete", 2]
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]], ["_id", "", [""]]];

if (!isServer || {!([_unit] call EFUNC(common,senderIs))} || {isNull _unit}) exitWith {false};
private _item = GVAR(store) getOrDefault [_id, createHashMap];
if (count _item isEqualTo 0) exitWith {false};
if !([_unit, _item] call FUNC(canEdit)) exitWith {
    [NOTE_TITLE, "Not deleted: it is not yours.", NOTE_WARN] remoteExecCall [QEFUNC(notify,notify), _unit];
    false
};
[_unit, _item, true] call FUNC(srvC2);
GVAR(store) deleteAt _id;
[_unit, _id, _item, []] call FUNC(srvHistory);
[_item get "side"] call FUNC(srvPublish);
true
