#include "script_component.hpp"
/*
 * Author: YonV
 * The radial menu's item on a TIC mark (FUNC(ticRadialTarget)): DELETE takes
 * it off every map of the side (FUNC(srvTicClear)).
 *
 * Arguments:
 * 0: Context <HASHMAP>
 *
 * Return Value:
 * Items [label, code, enabled, danger] <ARRAY>
 *
 * Example:
 * [_context] call tacbft_messaging_fnc_ticRadialItems
 *
 * Public: No
 */

params [["_context", createHashMap, [createHashMap]]];

if ((_context getOrDefault ["kind", ""]) isNotEqualTo TIC_RADIAL_KIND) exitWith {[]};
[["DELETE", {
    params ["_context"];
    [player, _context get "target"] remoteExecCall [QFUNC(srvTicClear), SERVER_OWNER];
}, true, true]]
