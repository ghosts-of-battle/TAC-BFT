#include "script_component.hpp"
/*
 * Author: YonV
 * The cursor on the bar's map: kept as the next press for the preview
 * (FUNC(barItem)), and while FREE is held, a point every FREE_STEP metres.
 *
 * Arguments:
 * Map MouseMoving: [control, x, y] <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * _map ctrlAddEventHandler ["MouseMoving", {_this call tacbft_draw_fnc_mouseMove}]
 *
 * Public: No
 */

params ["_map", "_mx", "_my"];

if !([] call FUNC(barActive)) exitWith {};
private _state = [] call FUNC(barState);
if ((_state getOrDefault ["map", controlNull]) isNotEqualTo _map) exitWith {};
private _at = _map ctrlMapScreenToWorld [_mx, _my];
_at = [_at # 0, _at # 1];
_state set ["cursor", _at];
if (_state getOrDefault ["freeDown", false]) then {
    private _points = _state get "points";
    if (_points isEqualTo [] || {((_points select -1) distance2D _at) >= FREE_STEP}) then {
        if (count _points < POINTS_MAX) then {_points pushBack _at};
    };
};
