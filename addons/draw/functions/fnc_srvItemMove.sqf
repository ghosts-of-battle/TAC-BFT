#include "script_component.hpp"
/*
 * Author: YonV
 * Server: moves an item by an offset (dragged on the map): every point
 * shifts, the C2 measure follows. Needs FUNC(canEdit). When C2 refuses the
 * moved control, the item stays where it was.
 *
 * Arguments:
 * 0: Who sent it <OBJECT>
 * 1: Item id <STRING>
 * 2: Offset [dx, dy] m <ARRAY>
 *
 * Return Value:
 * Moved <BOOL>
 *
 * Example:
 * [player, "D12", [40, -15]] remoteExecCall ["tacbft_draw_fnc_srvItemMove", 2]
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]], ["_id", "", [""]], ["_offset", [], [[]], 2]];

if (!isServer || {!([_unit] call EFUNC(common,senderIs))} || {isNull _unit}) exitWith {false};
private _item = GVAR(store) getOrDefault [_id, createHashMap];
if (count _item isEqualTo 0 || {!([_unit, _item] call FUNC(canEdit))}) exitWith {false};
_offset params [["_dx", 0, [0]], ["_dy", 0, [0]]];
private _was = [_item get "points", _item get "edited"];
_item set ["points", (_item get "points") apply {[(_x # 0) + _dx, (_x # 1) + _dy]}];
_item set ["edited", [getPlayerUID _unit, name _unit, [] call FUNC(dtg)]];
private _measure = [_unit, _item] call FUNC(srvC2);
// C2 refused the moved control (it said why): the item stays where it was.
if (_measure isEqualTo C2_REFUSED) exitWith {
    _item set ["points", _was # 0];
    _item set ["edited", _was # 1];
    [_item get "side"] call FUNC(srvPublish);
    false
};
_item set ["measure", _measure];
[_item get "side"] call FUNC(srvPublish);
true
