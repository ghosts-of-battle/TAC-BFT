#include "script_component.hpp"
/*
 * Author: YonV
 * Server: the PAC's radio layouts, over the mission's (FUNC(radioPlan)). Every
 * player's radios are set from his layout again. [] gives the mission's back.
 *
 * Arguments:
 * 0: Layouts, in FUNC(radioPlan)'s form, for the radio mod loaded <ARRAY> (optional, default [])
 *
 * Return Value:
 * None
 *
 * Example:
 * [[["standard", "STANDARD", [["SR", 1, 0, "B", 7, [[1, "CMD", 101, 101, 0]]]]]]] call tacbft_common_fnc_radioPlanSet
 *
 * Public: Yes
 */

params [["_layouts", [], [[]]]];

if (!isServer) exitWith {};

GVAR(radioPlanPac) = _layouts;
publicVariable QGVAR(radioPlanPac);
