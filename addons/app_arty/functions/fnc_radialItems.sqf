#include "script_component.hpp"
/*
 * Author: YonV
 * ARTY's radial item (docs/new/PLAN_ATAK_STYLE.md step 17): FIRE MISSION
 * HERE on anything pressed, while you have a gun (FUNC(gun)) - the pressed
 * point becomes ARTY's target (GVAR(artyTarget)) and ARTY opens on its
 * firing solution.
 *
 * Arguments:
 * 0: Context, from tacbft_tacpad_fnc_radialContext <HASHMAP>
 *
 * Return Value:
 * Items [[label, code, enabled, danger], ...] <ARRAY>
 *
 * Example:
 * [_context] call tacbft_app_arty_fnc_radialItems
 *
 * Public: No
 */

params [["_context", createHashMap, [createHashMap]]];

if (isNull ([] call FUNC(gun))) exitWith {[]};
[[RADIAL_FIRE_MISSION, {
    params ["_context"];
    private _pos = _context get "pos";
    GVAR(artyTarget) = AGLToASL [_pos # 0, _pos # 1, 0];
    uiNamespace setVariable [QGVAR(tab), TAB_CALC];
    [APP_ID, [], true] call EFUNC(tacpad,openApp);
}, true, false]]
