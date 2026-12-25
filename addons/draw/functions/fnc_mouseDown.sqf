#include "script_component.hpp"
/*
 * Author: YonV
 * A press on the bar's map (DESIGN_BFT_UI.md section 14, DRAW row):
 *
 *     MARKER    the icon goes where pressed (not on a track: that is its
 *               icon menu); on AXIS a point (2 to 6), a right press ends;
 *               on a graphic the start, then the end
 *     LINE      a point; a right press ends
 *     SQUARE    a corner, then the other
 *     CIRCLE    the centre, then the edge
 *     FREE      the line starts; it follows the mouse until release
 *
 * A press on one's own item with nothing being drawn starts a drag.
 *
 * Arguments:
 * Map MouseButtonDown: [control, button, x, y, shift, ctrl, alt] <ARRAY>
 *
 * Return Value:
 * Handled <BOOL>
 *
 * Example:
 * _map ctrlAddEventHandler ["MouseButtonDown", {_this call tacbft_draw_fnc_mouseDown}]
 *
 * Public: No
 */

params ["_map", "_button", "_mx", "_my", "_shift", "_ctrl", "_alt"];

if (!([] call FUNC(barActive)) || {_shift || _ctrl || _alt}) exitWith {false};
private _state = [] call FUNC(barState);
_state set ["map", _map];
private _at = _map ctrlMapScreenToWorld [_mx, _my];
_at = [_at # 0, _at # 1];
private _points = _state get "points";
private _done = _state get "done";
private _tool = _state get "tool";
private _axis = (_state get "axis") isNotEqualTo "";
private _task = (_state get "task") isNotEqualTo "";
private _changed = true;

switch (true) do {
    case (_tool isEqualTo TOOL_MARKER && _axis): {
        if (_button isEqualTo MOUSE_LEFT && {!_done} && {count _points < AXIS_POINTS_MAX}) then {_points pushBack _at};
        if (_button isEqualTo MOUSE_RIGHT && {count _points >= AXIS_POINTS_MIN}) then {_state set ["done", true]};
    };
    case (_tool isEqualTo TOOL_MARKER && _task);
    case (_tool in [TOOL_SQUARE, TOOL_CIRCLE]): {
        if (_button isEqualTo MOUSE_LEFT && {!_done}) then {
            _points pushBack _at;
            if (count _points >= 2) then {_state set ["done", true]};
        };
    };
    case (_tool isEqualTo TOOL_LINE): {
        if (_button isEqualTo MOUSE_LEFT && {!_done} && {count _points < POINTS_MAX}) then {_points pushBack _at};
        if (_button isEqualTo MOUSE_RIGHT && {count _points >= LINE_POINTS_MIN}) then {_state set ["done", true]};
    };
    case (_tool isEqualTo TOOL_FREE): {
        if (_button isEqualTo MOUSE_LEFT && {!_done}) then {
            _state set ["points", [_at]];
            _state set ["freeDown", true];
        };
    };
    default {
        // MARKER: a drag of one's own item, else the icon's place - never
        // over a track, whose press is its icon menu.
        if (_button isNotEqualTo MOUSE_LEFT) exitWith {_changed = false};
        // A map tool picked under MAP TOOLS (ruler, protractor...) takes the press.
        if ((missionNamespace getVariable [QEGVAR(maptools,tool), ""]) isNotEqualTo "") exitWith {_changed = false};
        private _own = [_map, [_mx, _my]] call FUNC(hit);
        if (count _own > 0 && {(_state get "edit") isEqualTo ""}) exitWith {
            _state set ["drag", true];
            _state set ["dragItem", _own get "id"];
            _state set ["dragFrom", _at];
            _changed = false;
        };
        if (([_map, [_mx, _my]] call EFUNC(bft,hitTest)) isNotEqualTo []) exitWith {_changed = false};
        _state set ["points", [_at]];
        _state set ["done", true];
    };
};
if (_changed) then {[] call FUNC(barRedraw)};
_changed
