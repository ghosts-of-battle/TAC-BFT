#include "script_component.hpp"
/*
 * Author: YonV
 * Notes how far the open radio board is scrolled, so the next draw of it
 * (FUNC(radioBoard)) stands at the same place.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_tacpad_fnc_radioKeepScroll
 *
 * Public: No
 */

private _body = uiNamespace getVariable [QGVAR(radioBody), controlNull];
if (isNull _body) exitWith {};
GVAR(radioScroll) = ((ctrlScrollValues _body) param [0, 0]) max 0;
