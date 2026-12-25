#include "script_component.hpp"
/*
 * Author: YonV
 * The Delete key over one's own item on the bar's map deletes it, as the
 * game's map deletes a marker (DESIGN_BFT_UI.md section 14). Ctrl+Z and
 * Ctrl+Y with the bar open are UNDO and REDO (FUNC(undo)).
 *
 * Arguments:
 * Display KeyDown: [display, key, shift, ctrl, alt] <ARRAY>
 *
 * Return Value:
 * Handled <BOOL>
 *
 * Example:
 * _display displayAddEventHandler ["KeyDown", {_this call tacbft_draw_fnc_keyDown}]
 *
 * Public: No
 */

params ["_display", "_key", "", ["_ctrl", false]];

// Ctrl+Z / Ctrl+Y: UNDO / REDO a whole shape (FUNC(undo)).
if (_ctrl && {_key in [KEY_Z, KEY_Y]} && {[] call FUNC(barActive)}) exitWith {
    [_key isEqualTo KEY_Y] call FUNC(undo);
    true
};

if (_key isNotEqualTo KEY_DELETE || {!([] call FUNC(barActive))}) exitWith {false};
private _map = ([] call FUNC(barState)) getOrDefault ["map", controlNull];
if (isNull _map) exitWith {false};
private _item = [_map, getMousePosition] call FUNC(hit);
if (count _item isEqualTo 0) exitWith {false};
private _id = _item get "id";
if ((_item get "channel") isEqualTo CHANNEL_MINE) then {
    [_id] call FUNC(mineSave);
} else {
    [player, _id] remoteExecCall [QFUNC(srvItemDelete), SERVER_OWNER];
};
if ((([] call FUNC(barState)) get "edit") isEqualTo _id) then {
    [] call FUNC(barCancel);
};
true
