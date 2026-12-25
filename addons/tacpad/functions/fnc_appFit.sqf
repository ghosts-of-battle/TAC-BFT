#include "script_component.hpp"
/*
 * Author: YonV
 * Shrinks an app's pane to what is in it, so a short app covers no more of the
 * map than it needs (user, 2026-12-12). Called after the app has drawn. A pane
 * already full stays as it is.
 *
 * Arguments:
 * 0: The app's body, from FUNC(appFrame) <CONTROL>
 * 1: Height of what was drawn in it <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_body, _y] call tacbft_tacpad_fnc_appFit
 *
 * Public: Yes
 */

params [["_body", controlNull, [controlNull]], ["_needed", 0, [0]]];

private _group = ctrlParentControlsGroup _body;
if (isNull _body || {isNull _group}) exitWith {};

private _spare = ((ctrlPosition _body) # 3) - _needed;
if (_spare <= 0) exitWith {};

(ctrlPosition _group) params ["_x", "_y", "_w", "_h"];
private _bottom = _h - _spare;
{
    if (ctrlParentControlsGroup _x isNotEqualTo _group) then {continue};
    (ctrlPosition _x) params ["_cx", "_cy", "_cw", "_ch"];
    if (_cy >= _bottom) then {
        // The frame's lower edge moves up.
        _x ctrlSetPosition [_cx, _cy - _spare, _cw, _ch];
    } else {
        _x ctrlSetPosition [_cx, _cy, _cw, _ch - ((_cy + _ch - _bottom) max 0)];
    };
    _x ctrlCommit 0;
} forEach (allControls _group);

_group ctrlSetPosition [_x, _y, _w, _bottom];
_group ctrlCommit 0;
