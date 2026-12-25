#include "script_component.hpp"
/*
 * Author: YonV
 * The cockpit's item in the radial menu: CAMERA HERE on a track, one with a target
 * number or any other (FUNC(camera)).
 *
 * Arguments:
 * 0: Context, from tacbft_tacpad_fnc_radialContext <HASHMAP>
 *
 * Return Value:
 * Items [[label, code, enabled, danger], ...] <ARRAY>
 *
 * Example:
 * [_context] call tacbft_hatchet_fnc_radialItems
 *
 * Public: No
 */

params [["_context", createHashMap, [createHashMap]]];

if ((_context getOrDefault ["kind", ""]) isNotEqualTo RADIAL_KIND_TRACK || {isNull ([] call FUNC(aircraft))}) exitWith {[]};
[["CAMERA HERE", {
    params ["_context"];
    [(_context get "target") param [3, []]] call FUNC(camera);
}, missionNamespace getVariable [GVAR(prefix) + VAR_CAMERA, false], false]]
