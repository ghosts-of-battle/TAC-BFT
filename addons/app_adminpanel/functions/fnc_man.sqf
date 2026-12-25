#include "script_component.hpp"
/*
 * Author: YonV
 * The man behind what was picked: the man himself, or a vehicle's commander
 * (objNull for an empty vehicle).
 *
 * Arguments:
 * 0: What was picked <OBJECT>
 *
 * Return Value:
 * The man <OBJECT>
 *
 * Example:
 * private _man = [GVAR(target)] call tacbft_app_adminpanel_fnc_man
 *
 * Public: No
 */

params [["_target", objNull, [objNull]]];

if (_target isKindOf "CAManBase") exitWith {_target};
effectiveCommander _target
