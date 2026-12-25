#include "script_component.hpp"
/*
 * Author: YonV
 * The map draw handler (TODO_BFT_DRAW_BAR.md "For Code" 4), on the tablet's
 * map, the vanilla map and the device overlays: every item this player reads
 * that the open device shows (FUNC(shown)), and on the bar's own map the
 * item being drawn or changed, at the cursor (TODO "For Code" 9).
 *
 * Arguments:
 * 0: Map control <CONTROL>
 *
 * Return Value:
 * None
 *
 * Example:
 * _map ctrlAddEventHandler ["Draw", {_this call tacbft_draw_fnc_draw}]
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]]];

if (isNull _map) exitWith {};
private _mpp = [_map] call FUNC(mapScale);
private _class = [] call EFUNC(bft,viewClass);
private _state = [] call FUNC(barState);
private _onBar = (_state getOrDefault ["map", controlNull]) isEqualTo _map && {[] call FUNC(barActive)};
private _editing = ["", _state getOrDefault ["edit", ""]] select _onBar;
{
    if ((_x get "id") isNotEqualTo _editing && {[_x, _class] call FUNC(shown)}) then {
        [_map, _x, 1, _mpp] call FUNC(drawItem);
    };
} forEach ([] call FUNC(items));

// The player's own range and bearing lines and nav line (steps 7, 8).
[_map] call FUNC(rbDraw);
// The squad's POINT HERE pointers.
[_map, _mpp] call FUNC(pointDraw);

if (!_onBar) exitWith {};
private _preview = [true] call FUNC(barItem);
if (count _preview > 0) then {
    _preview set ["measure", ""];
    [_map, _preview, 0.8, _mpp] call FUNC(drawItem);
    // The presses so far, as dots.
    {
        _map drawIcon [DOT_ICON, [1, 1, 1, 1], _x, 8, 8, 0, "", 0];
    } forEach (_state getOrDefault ["points", []]);
};
