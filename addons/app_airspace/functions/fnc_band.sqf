#include "script_component.hpp"
/*
 * Author: YonV
 * A measure's altitude band in the player's flight units.
 *
 * Arguments:
 * 0: Floor, metres over the ground <NUMBER>
 * 1: Ceiling, metres, -1 for no band <NUMBER>
 *
 * Return Value:
 * Text, e.g. "GROUND TO 1000 FT" <STRING>
 *
 * Example:
 * [0, 300] call tacbft_app_airspace_fnc_band
 *
 * Public: No
 */

params [["_floor", -1, [0]], ["_ceiling", -1, [0]]];

if (_ceiling < 0) exitWith {"ALL HEIGHTS"};
private _top = [SAY_ALT, _ceiling] call EFUNC(flight,say);
if (_floor <= 0) exitWith {format ["TO %1", _top]};
format ["%1 TO %2", [SAY_ALT, _floor] call EFUNC(flight,say), _top]
