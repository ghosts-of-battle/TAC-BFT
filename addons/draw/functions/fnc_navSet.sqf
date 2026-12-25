#include "script_component.hpp"
/*
 * Author: YonV
 * Sets the player's nav target (docs/new/PLAN_ATAK_STYLE.md step 8) - a point
 * or a unit, followed live, in place of the route there was - or clears it with
 * []. The tablet's map draws it (FUNC(navDraw)); the wrist and the phone read it
 * (tacbft_draw_navTo). More points are added by FUNC(navAdd).
 *
 * Arguments:
 * 0: Target: a unit or a point [x, y], [] to clear <OBJECT, ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_pos] call tacbft_draw_fnc_navSet
 *
 * Public: Yes
 */

params [["_target", [], [objNull, []]]];

if (_target isEqualType objNull && {isNull _target}) then {_target = []};
uiNamespace setVariable [QGVAR(navArm), false];
[[[_target], []] select (_target isEqualTo [])] call FUNC(navStore);
