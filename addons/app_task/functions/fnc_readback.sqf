#include "script_component.hpp"
/*
 * Author: YonV
 * What READBACK says: lines 4 and 6 of the 9-line and the restrictions.
 *
 * Arguments:
 * 0: The tasking's values (tacbft_flight_fnc_taskBody) <HASHMAP>
 *
 * Return Value:
 * Text <STRING>
 *
 * Example:
 * [_values] call tacbft_app_task_fnc_readback
 *
 * Public: No
 */

params [["_values", createHashMap, [createHashMap]]];

private _out = [];
private _elevation = _values getOrDefault [KEY_ELEVATION, ""];
if (_elevation isNotEqualTo "") then {_out pushBack format ["ELEVATION %1", _elevation]};
private _target = _values getOrDefault [KEY_TARGET, ""];
if (_target isEqualType [] && {count _target >= 2}) then {_target = [_target] call EFUNC(devices,overlayGrid)};
if (_target isNotEqualTo "") then {_out pushBack format ["TARGET %1", _target]};
private _limits = _values getOrDefault [KEY_REMARKS, ""];
if (_limits isEqualType "" && {trim _limits isNotEqualTo ""}) then {_out pushBack trim _limits};
_out joinString ", "
