#include "script_component.hpp"
/*
 * Author: YonV
 * SQUAD's radial item (docs/new/PLAN_ATAK_STYLE.md step 17): SQUAD on a man
 * of your own squad opens SQUAD on his member page (he is the selected man,
 * tacbft_tacpad_apps_squadSelected).
 *
 * Arguments:
 * 0: Context, from tacbft_tacpad_fnc_radialContext <HASHMAP>
 *
 * Return Value:
 * Items [[label, code, enabled, danger], ...] <ARRAY>
 *
 * Example:
 * [_context] call tacbft_app_squad_fnc_radialItems
 *
 * Public: No
 */

params [["_context", createHashMap, [createHashMap]]];

if ((_context getOrDefault ["kind", ""]) isNotEqualTo RADIAL_KIND_TRACK) exitWith {[]};
private _target = _context getOrDefault ["target", []];
private _unit = [objNull, _target param [2, objNull]] select (_target isEqualType []);
if !(_unit isEqualType objNull && {alive _unit} && {_unit in units group (call CBA_fnc_currentUnit)}) exitWith {[]};
[[RADIAL_SQUAD, {
    params ["_context"];
    EGVAR(tacpad_apps,squadSelected) = (_context get "target") # 2;
    [APP_ID, [], true] call EFUNC(tacpad,openApp);
}, true, false]]
