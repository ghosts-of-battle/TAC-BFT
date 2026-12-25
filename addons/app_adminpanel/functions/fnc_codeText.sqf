#include "script_component.hpp"
/*
 * Author: YonV
 * A run's answer as one short line.
 *
 * Arguments:
 * 0: The answer <ANY>
 *
 * Return Value:
 * The line <STRING>
 *
 * Example:
 * [_result] call tacbft_app_adminpanel_fnc_codeText
 *
 * Public: No
 */

params ["_result"];

if (isNil "_result") exitWith {"NOTHING"};
(str _result) select [0, CODE_RESULT_MAX]
