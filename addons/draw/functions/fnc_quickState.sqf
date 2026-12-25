#include "script_component.hpp"
/*
 * Author: YonV
 * DROP MARK's picks: the mark last used, kept in the profile, and the layer it
 * goes on - or sets one of them. The layer is the draw bar's own (its state's
 * "channel", FUNC(barState)): one layer for all a player puts on the map -
 * DRAW ON LAYER, DROP MARK, DROP HERE and the map's layer drop-down
 * (FUNC(layerDrop); user, 2026-12-24: "that drop down will be where you draw
 * this marker"); the profile keeps a copy for the next game. A channel the
 * player may no longer place on gives way to the first he may.
 *
 * Arguments:
 * 0: What to set: "mark" or "channel"; "" to read <STRING> (optional, default "")
 * 1: Its value <NUMBER or STRING> (optional, default "")
 *
 * Return Value:
 * [mark 1 to QUICK_MARKS, channel id] <ARRAY>
 *
 * Example:
 * [] call tacbft_draw_fnc_quickState
 *
 * Public: No
 */

params [["_what", "", [""]], ["_value", "", ["", 0]]];

private _state = +(profileNamespace getVariable [QUICK_PROFILE, QUICK_DEFAULT]);
if !(_state isEqualTypeArray [0, ""]) then {_state = +QUICK_DEFAULT};
private _bar = [] call FUNC(barState);
_state set [1, _bar getOrDefault ["channel", _state # 1]];
private _at = ["mark", "channel"] find _what;
if (_at >= 0) then {
    _state set [_at, _value];
    profileNamespace setVariable [QUICK_PROFILE, _state];
    if (_at isEqualTo 1) then {_bar set ["channel", _value]};
};
_state set [0, ((_state # 0) max 1) min QUICK_MARKS];
if !([player, _state # 1] call FUNC(canPlace)) then {
    private _open = ([] call FUNC(channels)) select {(_x # 0) isNotEqualTo CHANNEL_MINE && {[player, _x # 0] call FUNC(canPlace)}};
    _state set [1, (_open param [0, [CHANNEL_MINE]]) # 0];
};
_state
