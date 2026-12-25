#include "script_component.hpp"
/*
 * Author: YonV
 * What a place in one of the player's orders may hold (FUNC(appOrder)): NONE, every
 * app, and for MORE's pages every map tool; with their names as the key labels say
 * them. What an order already holds is always in, here now or not.
 *
 * Arguments:
 * 0: ORDER_MORE or ORDER_CYCLE <STRING>
 *
 * Return Value:
 * 0: The ids, "" for NONE <ARRAY>
 * 1: Their names <ARRAY>
 *
 * Example:
 * ["more"] call tacbft_devices_fnc_orderChoices
 *
 * Public: No
 */

params [["_which", ORDER_MORE, [""]]];

private _ids = [""];
if (_which isEqualTo ORDER_MORE) then {
    _ids append ((keys GVAR(mfTools)) apply {TOOL_KEY_PREFIX + _x} select {_x isNotEqualTo (TOOL_KEY_PREFIX + MF_TOOL_MORE)});
};
_ids pushBackUnique MSG_APP;
{
    if ([_x # 0] call FUNC(appReady)) then {_ids pushBackUnique (_x # 0)};
} forEach ([] call FUNC(mfTiles));
// The apps only there in an aircraft are offered on the ground too.
{
    if ((_x # 0) in MF_FLIGHT_APPS && {(_x # 0) in EGVAR(tacpad,appHandlers)}) then {_ids pushBackUnique (_x # 0)};
} forEach ([true] call EFUNC(tacpad,appConfig));
{_ids pushBackUnique _x} forEach ([_which] call FUNC(appOrder));

// By name, NONE first.
private _named = (_ids - [""]) apply {[[_x] call FUNC(keyWord), _x]};
_named sort true;
[[""] + (_named apply {_x # 1}), [ORDER_NONE_NAME] + (_named apply {_x # 0})]
