#include "script_component.hpp"
/*
 * Author: YonV
 * MEDIC's radial item (docs/new/PLAN_ATAK_STYLE.md step 17): MEDIC on a man
 * opens MEDIC on his patient page (GVAR(patient), kept through the open as
 * SHOW ON MAP keeps it - GVAR(keepPatient)).
 *
 * Arguments:
 * 0: Context, from tacbft_tacpad_fnc_radialContext <HASHMAP>
 *
 * Return Value:
 * Items [[label, code, enabled, danger], ...] <ARRAY>
 *
 * Example:
 * [_context] call tacbft_app_medic_fnc_radialItems
 *
 * Public: No
 */

params [["_context", createHashMap, [createHashMap]]];

if ((_context getOrDefault ["kind", ""]) isNotEqualTo RADIAL_KIND_TRACK) exitWith {[]};
private _target = _context getOrDefault ["target", []];
private _unit = [objNull, _target param [2, objNull]] select (_target isEqualType []);
if !(_unit isEqualType objNull && {_unit isKindOf "CAManBase"}) exitWith {[]};
[[RADIAL_MEDIC, {
    params ["_context"];
    GVAR(patient) = (_context get "target") # 2;
    GVAR(keepPatient) = true;
    [APP_ID, [], true] call EFUNC(tacpad,openApp);
}, true, false]]
