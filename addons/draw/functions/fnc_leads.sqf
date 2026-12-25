#include "script_component.hpp"
/*
 * Author: YonV
 * Whether a unit leads, for which way his marks go (user, 2026-12-20: "map
 * layers markers are two way, leaders down and players send up"): he is his
 * group's leader, from the game; TAC-BFT has no roles. A leader's marks go to
 * everyone on the layer, anyone else's to his squad and the leaders on it
 * (FUNC(canRead)).
 *
 * Arguments:
 * 0: Unit <OBJECT>
 *
 * Return Value:
 * Leads <BOOL>
 *
 * Example:
 * [player] call tacbft_draw_fnc_leads
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]]];

if (isNull _unit) exitWith {false};
leader group _unit isEqualTo _unit
