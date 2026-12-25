#include "script_component.hpp"
/*
 * Author: YonV
 * Runs code once a left drag on a map has gone MAP_DRAG_BREAK_PX from where
 * it was pressed: what lets go of a map's FOLLOW (user, 2026-12-24, the ATAK:
 * "I should be able to left click and move the map around"). A press that
 * does not move is left to the map's other handlers.
 *
 * Arguments:
 * 0: Map <CONTROL>
 * 1: Code, given the map as _this <CODE>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_map, {(ctrlParent _this) setVariable ["follow", false]}] call tacbft_tacpad_fnc_mapDragBreak
 *
 * Public: Yes
 */

params [["_map", controlNull, [controlNull]], ["_code", {}, [{}]]];
if (isNull _map) exitWith {};

_map setVariable [QGVAR(dragBreak), _code];
_map ctrlAddEventHandler ["MouseButtonDown", {
    params ["_map", "_button", "_x", "_y"];
    // Left or right: the map pans on either.
    if (_button in [0, 1]) then {_map setVariable [QGVAR(dragFrom), [_x, _y]]};
}];
_map ctrlAddEventHandler ["MouseButtonUp", {(_this select 0) setVariable [QGVAR(dragFrom), []]}];
_map ctrlAddEventHandler ["MouseMoving", {
    params ["_map", "_x", "_y"];
    private _from = _map getVariable [QGVAR(dragFrom), []];
    if (_from isEqualTo []) exitWith {};
    if (abs ((_x - (_from select 0)) / pixelW) > MAP_DRAG_BREAK_PX || {abs ((_y - (_from select 1)) / pixelH) > MAP_DRAG_BREAK_PX}) then {
        _map setVariable [QGVAR(dragFrom), []];
        _map call (_map getVariable [QGVAR(dragBreak), {}]);
    };
}];
