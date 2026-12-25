#include "script_component.hpp"
/*
 * Author: YonV
 * The items this player sees: his side's published list
 * (tacbft_draw_items_<SIDE>, FUNC(srvPublish)) on the channels he reads
 * (FUNC(canRead)), and his own MY MAP items. Rebuilt only when the list
 * changes. The answer is shared - read it, do not change it.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Items <ARRAY> of <HASHMAP>
 *
 * Example:
 * [] call tacbft_draw_fnc_items
 *
 * Public: Yes
 */

private _raw = missionNamespace getVariable [format ["%1_%2", QGVAR(items), [side group player] call EFUNC(common,sideToText)], []];
GVAR(itemCache) params [["_seen", 0], ["_mineSeen", -1], ["_list", []]];
if (_raw isEqualTo _seen && _mineSeen isEqualTo GVAR(mineSerial)) exitWith {_list};

_list = (_raw apply {createHashMapFromArray _x}) select {[player, _x] call FUNC(canRead)};
_list append values GVAR(mine);
GVAR(itemCache) = [_raw, GVAR(mineSerial), _list];
_list
