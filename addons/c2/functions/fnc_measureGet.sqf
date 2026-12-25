#include "script_component.hpp"
/*
 * Author: YonV
 * One measure by its id: the server's own record on the server, the published
 * copy elsewhere (FUNC(measureList)).
 *
 * Arguments:
 * 0: Measure id <STRING>
 *
 * Return Value:
 * Measure, an empty hashmap for none <HASHMAP>
 *
 * Example:
 * ["M12"] call tacbft_c2_fnc_measureGet
 *
 * Public: No
 */

params [["_id", "", [""]]];

if (isServer) exitWith {GVAR(measures) getOrDefault [_id, createHashMap]};
private _list = [] call FUNC(measureList);
_list param [_list findIf {(_x getOrDefault ["id", ""]) isEqualTo _id}, createHashMap]
