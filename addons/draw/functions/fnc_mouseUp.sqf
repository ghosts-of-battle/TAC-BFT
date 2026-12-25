#include "script_component.hpp"
/*
 * Author: YonV
 * A release on the bar's map: FREE ends (the line thinned, FUNC(simplify)),
 * and a drag of one's own item moves it by how far it went (the server's
 * FUNC(srvItemMove), or MY MAP's own save).
 *
 * Arguments:
 * Map MouseButtonUp: [control, button, x, y] <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * _map ctrlAddEventHandler ["MouseButtonUp", {_this call tacbft_draw_fnc_mouseUp}]
 *
 * Public: No
 */

params ["_map", "_button", "_mx", "_my"];

if (_button isNotEqualTo MOUSE_LEFT || !([] call FUNC(barActive))) exitWith {};
private _state = [] call FUNC(barState);
private _at = _map ctrlMapScreenToWorld [_mx, _my];

if (_state getOrDefault ["freeDown", false]) exitWith {
    _state set ["freeDown", false];
    private _points = [_state get "points"] call FUNC(simplify);
    _state set ["points", _points];
    _state set ["done", count _points >= LINE_POINTS_MIN];
    [] call FUNC(barRedraw);
};

if (_state getOrDefault ["drag", false]) exitWith {
    _state set ["drag", false];
    private _from = _state getOrDefault ["dragFrom", _at];
    private _offset = [(_at # 0) - (_from # 0), (_at # 1) - (_from # 1)];
    if ((_from distance2D _at) < HIT_PX * ([_map] call FUNC(mapScale))) exitWith {};
    private _id = _state getOrDefault ["dragItem", ""];
    private _item = [_id] call FUNC(itemGet);
    if (count _item isEqualTo 0) exitWith {};
    if ((_item get "channel") isEqualTo CHANNEL_MINE) then {
        private _moved = +_item;
        _moved set ["points", (_item get "points") apply {[(_x # 0) + (_offset # 0), (_x # 1) + (_offset # 1)]}];
        [_moved toArray false] call FUNC(mineSave);
    } else {
        [player, _id, _offset] remoteExecCall [QFUNC(srvItemMove), SERVER_OWNER];
    };
};
