#include "script_component.hpp"
/*
 * Author: YonV
 * The track under a point on a map: the nearest drawn track or squad circle
 * within MENU_HIT_PX screen pixels. You are never a hit.
 *
 * Arguments:
 * 0: Map control <CONTROL>
 * 1: Screen point [x, y] <ARRAY>
 *
 * Return Value:
 * [id, kind, object, pos], [] for none <ARRAY>
 *
 * Example:
 * [_map, [_x, _y]] call tacbft_bft_fnc_hitTest
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]], ["_point", [0, 0], [[]], 2]];

if (isNull _map) exitWith {[]};
_point params ["_px", "_py"];

private _best = [];
private _bestD = MENU_HIT_PX;
private _fnc_try = {
    params ["_pos", "_hit"];
    (_map ctrlMapWorldToScreen _pos) params ["_sx", "_sy"];
    private _d = sqrt ((((_sx - _px) / pixelW) ^ 2) + (((_sy - _py) / pixelH) ^ 2));
    if (_d < _bestD) then {
        _bestD = _d;
        _best = _hit;
    };
};

// Registered rows have no id and no menu; a zoom-ruled row only where drawn.
private _zoomedIn = ctrlMapScale _map <= ZOOM_IN_SCALE;
{
    if ((_x select DRAW_ID) isEqualTo "") then {continue};
    private _zoom = _x param [DRAW_ZOOM, ZOOM_ANY];
    if ((_zoom isEqualTo ZOOM_IN && !_zoomedIn) || {_zoom isEqualTo ZOOM_OUT && _zoomedIn}) then {continue};
    private _pos = _x select DRAW_POS;
    [_pos, [_x select DRAW_ID, _x select DRAW_KIND, _x select DRAW_OBJECT, _pos]] call _fnc_try;
} forEach GVAR(drawList);

// The squad circles are drawn from their records (FUNC(drawMembers)).
{
    if (isNull _x || _x isEqualTo ACE_player) then {continue};
    private _rec = GVAR(tracks) getOrDefault [hashValue _x, []];
    if (_rec isEqualTo []) then {continue};
    private _pos = _rec select TRACK_POS;
    [_pos, [_rec select TRACK_ID, KIND_SQUAD, _x, _pos]] call _fnc_try;
} forEach (missionNamespace getVariable [QGVAR(memberUnits), []]);

_best
