#include "script_component.hpp"
/*
 * Author: YonV
 * Puts an app, a map tool or nothing in one place of the player's own order
 * (FUNC(appOrder)), from SETTINGS > KEYS. One that already had a place swaps with
 * it. The first change keeps the rest of the usual order as it is.
 *
 * Arguments:
 * 0: ORDER_MORE or ORDER_CYCLE <STRING>
 * 1: The place, from 0 <NUMBER>
 * 2: App id or "tool:" id, "" for none <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["cycle", 0, "weather"] call tacbft_devices_fnc_orderPick
 *
 * Public: No
 */

params [["_which", ORDER_MORE, [""]], ["_at", 0, [0]], ["_value", "", [""]]];

private _order = +([_which] call FUNC(appOrder));
while {count _order <= _at} do {_order pushBack ""};
private _from = [_order find _value, -1] select (_value isEqualTo "");
if (_from >= 0) then {_order set [_from, _order select _at]};
_order set [_at, _value];
while {count _order > 1 && {(_order select -1) isEqualTo ""}} do {_order deleteAt -1};

[
    [QGVAR(moreOrder), QGVAR(cycleOrder)] select (_which isEqualTo ORDER_CYCLE),
    (_order apply {[_x, ORDER_NONE] select (_x isEqualTo "")}) joinString ","
] call EFUNC(tacpad_apps,setSetting);
