#include "script_component.hpp"
/*
 * Author: YonV
 * Turns the compass needle (FUNC(compass)) to north from where you face - the
 * maps are north up, so facing east it points left - and colours it with the
 * player's day or night compass colour (tacbft_tacpad_compassDay /
 * compassNight; night under COMPASS_NIGHT_SUN). Only when either changed.
 *
 * Arguments:
 * 0: The needle <CONTROL>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_needle] call tacbft_tacpad_fnc_compassTick
 *
 * Public: No
 */

params [["_needle", controlNull, [controlNull]]];

if (isNull _needle) exitWith {};
private _unit = call CBA_fnc_currentUnit;
if (isNull _unit) exitWith {};
private _night = sunOrMoon < COMPASS_NIGHT_SUN;
private _colour = [GVAR(compassDay), GVAR(compassNight)] select _night;
if (_colour isNotEqualTo (_needle getVariable [QGVAR(colour), []])) then {
    _needle setVariable [QGVAR(colour), _colour];
    _needle ctrlSetTextColor _colour;
};
private _turn = (COMPASS_DEGREES - round getDirVisual vehicle _unit) mod COMPASS_DEGREES;
if (_turn isEqualTo (_needle getVariable [QGVAR(turn), -1])) exitWith {};
_needle setVariable [QGVAR(turn), _turn];
_needle ctrlSetAngle [_turn, 0.5, 0.5];
