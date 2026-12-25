#include "script_component.hpp"
/*
 * Author: YonV
 * A bearing said: three figures and the degree sign.
 *
 * Arguments:
 * 0: Degrees <NUMBER>
 *
 * Return Value:
 * Text, e.g. "045°" <STRING>
 *
 * Example:
 * [45] call tacbft_app_threat_fnc_bearing
 *
 * Public: No
 */

params [["_degrees", 0, [0]]];

([round _degrees mod DEG_FULL, DIGITS_BEARING] call CBA_fnc_formatNumber) + toString [176]
