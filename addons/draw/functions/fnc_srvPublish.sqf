#include "script_component.hpp"
/*
 * Author: YonV
 * Sends a side's items to every machine (JIP included): one public variable
 * per side, tacbft_draw_items_<SIDE>, the items as pair arrays. Each client
 * keeps the channels it reads (FUNC(items)). Marks the store to be saved.
 *
 * Arguments:
 * 0: Side <SIDE>
 *
 * Return Value:
 * None
 *
 * Example:
 * [west] call tacbft_draw_fnc_srvPublish
 *
 * Public: No
 */

params [["_side", sideUnknown, [sideUnknown]]];

if (!isServer) exitWith {};
private _rows = (values GVAR(store)) select {(_x get "side") isEqualTo _side} apply {_x toArray false};
missionNamespace setVariable [format ["%1_%2", QGVAR(items), [_side] call EFUNC(common,sideToText)], _rows, true];
GVAR(dirty) = true;
