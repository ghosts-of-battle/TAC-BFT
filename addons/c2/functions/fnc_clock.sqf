#include "script_component.hpp"
/*
 * Author: YonV
 * The game clock as the board and the reports show it, "hh:mm".
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Time <STRING>
 *
 * Example:
 * [] call tacbft_c2_fnc_clock  // "14:05"
 *
 * Public: No
 */

date params ["", "", "", "_hh", "_mm"];
format ["%1:%2", [_hh, 2] call CBA_fnc_formatNumber, [_mm, 2] call CBA_fnc_formatNumber]
