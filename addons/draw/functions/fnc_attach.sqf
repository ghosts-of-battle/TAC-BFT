#include "script_component.hpp"
/*
 * Author: YonV
 * Hangs the drawing on a map control (the tablet's, the vanilla map, the
 * device overlays) - once - and, for the presses, the mouse handlers that
 * only act while the bar is up (FUNC(barActive)), and the Delete key on its
 * display.
 *
 * Arguments:
 * 0: Map control <CONTROL>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_map] call tacbft_draw_fnc_attach
 *
 * Public: Yes
 */

params [["_map", controlNull, [controlNull]]];

if (isNull _map || {_map getVariable [QGVAR(attached), false]}) exitWith {};
_map setVariable [QGVAR(attached), true];
_map ctrlAddEventHandler ["Draw", {_this call FUNC(draw)}];
_map ctrlAddEventHandler ["MouseButtonDown", {_this call FUNC(mouseDown)}];
_map ctrlAddEventHandler ["MouseButtonUp", {_this call FUNC(mouseUp)}];
_map ctrlAddEventHandler ["MouseMoving", {_this call FUNC(mouseMove)}];
_map ctrlAddEventHandler ["MouseButtonDblClick", {_this call FUNC(dblClick)}];
// An armed quick drop lands on the next press (FUNC(quickClick)).
_map ctrlAddEventHandler ["MouseButtonClick", {_this call FUNC(quickClick)}];
// So do the two ends of a new range and bearing line (FUNC(rbClick)).
_map ctrlAddEventHandler ["MouseButtonClick", {_this call FUNC(rbClick)}];
// And NAV's points, while it takes them (FUNC(navClick)); with its pane up a
// point or the line of the route can be dragged.
_map ctrlAddEventHandler ["MouseButtonDown", {_this call FUNC(navDown)}];
_map ctrlAddEventHandler ["MouseMoving", {_this call FUNC(navMove)}];
_map ctrlAddEventHandler ["MouseButtonUp", {_this call FUNC(navUp)}];
_map ctrlAddEventHandler ["MouseButtonClick", {_this call FUNC(navClick)}];
private _display = ctrlParent _map;
if (!isNull _display && {!(_display getVariable [QGVAR(keyWired), false])}) then {
    _display setVariable [QGVAR(keyWired), true];
    _display displayAddEventHandler ["KeyDown", {_this call FUNC(keyDown)}];
};
