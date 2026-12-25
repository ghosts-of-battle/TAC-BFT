#include "script_component.hpp"
/*
 * Author: YonV
 * The icon menu's pins on a map, every frame: SET PATH (a line from you to
 * the track), RANGE LINE (the same line with bearing and distance), LOCK (the
 * map centred on the track) and the waypoint marker. A pin whose track has
 * gone is dropped.
 *
 * Arguments:
 * 0: Map control <CONTROL>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_map] call tacbft_bft_fnc_drawOverlays
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]]];

private _origin = getPosATLVisual ACE_player;
private _colour = GVAR(colourSelected) select [0, 3];
_colour pushBack 1;

{
    _x params ["_var", "_label"];
    private _id = missionNamespace getVariable [_var, ""];
    if (_id isEqualTo "") then {continue};
    private _rec = [_id] call FUNC(trackById);
    if (_rec isEqualTo []) then {
        missionNamespace setVariable [_var, ""];
        continue;
    };
    private _pos = _rec select TRACK_POS;
    _map drawLine [_origin, _pos, _colour];
    if (_label) then {
        private _mid = (_origin vectorAdd _pos) vectorMultiply HALF;
        private _text = format ["%1  %2 m", round (_origin getDir _pos), round (_origin distance2D _pos)];
        [_map, _mid, _text, _colour, "center"] call FUNC(drawLabel);
    };
} forEach [[QGVAR(path), false], [QGVAR(rangeLine), true]];

private _locked = GVAR(locked);
if (_locked isEqualTo "") exitWith {};
private _rec = [_locked] call FUNC(trackById);
if (_rec isEqualTo []) exitWith {GVAR(locked) = ""};
_map ctrlMapAnimAdd [0, ctrlMapScale _map, _rec select TRACK_POS];
ctrlMapAnimCommit _map;
