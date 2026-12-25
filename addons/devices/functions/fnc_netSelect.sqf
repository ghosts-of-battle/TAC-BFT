#include "script_component.hpp"
/*
 * Author: YonV
 * SELECT NET N - makes net button N the active net (FUNC(netChip)); the rows
 * turn to its page. With TFAR or ACRE the number is a chip of the first radio's
 * row (FUNC(radioChip)). Every one is a CBA keybind.
 *
 * Not consumed when there is no such net or it is the ringing cell, so the
 * key falls through to the game.
 *
 * Arguments:
 * 0: Net number, 1-based <NUMBER>
 * 1: Pressed as a key, not a chip <BOOL> (optional, default false)
 *
 * Return Value:
 * Handled <BOOL>
 *
 * Example:
 * [2] call tacbft_devices_fnc_netSelect
 *
 * Public: No
 */

params [["_number", 0, [0]], ["_key", false, [false]]];

// ACRE or TFAR (no suite voice): the number is a chip of the first radio's row
// (FUNC(radioChip); user, 2026-12-20).
if (isNil QEFUNC(voice,setActive)) exitWith {[0, _number] call FUNC(radioChip)};

private _entry = [_number] call FUNC(netChip);
_entry params ["", "", ["_active", false, [false]], ["_netId", "", [""]], "", "", "", ["_kind", "", [""]]];
if (_netId isEqualTo "" || _kind isEqualTo NET_KIND_RING) exitWith {
    INFO_2("select net %1: no net on that button (nets %2)",_number,([] call FUNC(netEntries)) apply {_x select 3});
    false
};

// a button off the page shown turns the rows to its page
GVAR(netPage) = floor ((_number - 1) / NET_PAGE_SIZE);
if (!_active && {!([_netId] call OPTFUNC(voice,setActive))}) then {
    INFO_2("select net %1: the voice system refused %2",_number,_netId);
};
[] call FUNC(overlayTick);
true
