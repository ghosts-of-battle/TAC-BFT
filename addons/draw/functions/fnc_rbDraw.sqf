#include "script_component.hpp"
/*
 * Author: YonV
 * Draws the player's range and bearing lines (step 7) and his nav route (step 8,
 * FUNC(navDraw)) on a map, in the accent. A line: the line, and at its middle
 * the range and the bearing from its first end. A unit's end follows him each
 * frame.
 *
 * Arguments:
 * 0: The map <CONTROL>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_map] call tacbft_draw_fnc_rbDraw
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]]];

private _lines = missionNamespace getVariable [QGVAR(rbLines), []];
if (_lines isEqualTo [] && {GVAR(navRoute) isEqualTo []}) exitWith {};

private _colour = [1, 1, 1, 1];
if (!isNil QEFUNC(devices,mfAccent)) then {_colour = [] call EFUNC(devices,mfAccent)};
{
    _x params ["_a", "_b"];
    private _from = [_a] call FUNC(rbPos);
    private _to = [_b] call FUNC(rbPos);
    if (_from isEqualTo [] || {_to isEqualTo []}) then {continue};
    _map drawLine [_from, _to, _colour];
    private _mid = [((_from # 0) + (_to # 0)) / 2, ((_from # 1) + (_to # 1)) / 2];
    _map drawIcon [BLANK_ICON, _colour, _mid, 0, 0, 0, [_from, _to] call FUNC(rbText), 2, RB_TEXT_SIZE, RB_FONT, "center"];
} forEach _lines;
[_map] call FUNC(navDraw);
