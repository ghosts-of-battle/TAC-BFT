#include "script_component.hpp"
/*
 * Author: YonV
 * Takes the help line down (FUNC(helpShow)), and stops one still waiting.
 *
 * Arguments:
 * 0: Display <DISPLAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_display] call tacbft_tacpad_fnc_helpHide
 *
 * Public: Yes
 */

params [["_display", displayNull, [displayNull]]];

if (isNull _display) exitWith {};
_display setVariable [QGVAR(helpWaiting), controlNull];
(_display getVariable [QGVAR(help), controlNull]) ctrlShow false;
