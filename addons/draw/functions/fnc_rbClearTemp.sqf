#include "script_component.hpp"
/*
 * Author: YonV
 * Takes away the range line the radial's RANGE LINE FROM ME put down, on the
 * player's next press on the map or when the screen closes (user, 2026-12-24:
 * "after you put a measurement line on here, the next thing you do should get
 * rid of it ... if not, we're just going to have random lines all over the map
 * with no way to clear them"). Lines from the RANGE LINE tool stay.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_draw_fnc_rbClearTemp
 *
 * Public: Yes
 */

if (isNil QGVAR(rbTemp)) exitWith {};
private _lines = missionNamespace getVariable [QGVAR(rbLines), []];
private _at = _lines find GVAR(rbTemp);
if (_at >= 0) then {_lines deleteAt _at};
GVAR(rbTemp) = nil;
[] call FUNC(barRedraw);
