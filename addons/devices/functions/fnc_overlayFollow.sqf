#include "script_component.hpp"
/*
 * Author: YonV
 * Keeps the walking view's map centred on the player at the player's zoom,
 * every frame. Hung on the map's own Draw event, which fires each frame the
 * map is drawn, so the man stays dead centre as he walks - the half-second
 * tick it used to ride on let him wander off the middle between updates
 * (user, 2026-10-19: "centre on the player, zoomed in, and follow the player -
 * this is very important").
 *
 * THE MIDDLE OF WHAT SHOWS (user, 2026-12-24, the flight panels' map: the
 * aircraft "needs to be in the center"): the map is aimed so the world under
 * the middle of its rectangle - where FUNC(overlayPlace) put it,
 * tacbft_bft_mapRect - is the man. What the last aim (GVAR(followAim)) missed
 * by is taken off the next one; with the map's transform right it is nothing.
 * Not checked in game: that the aircraft sat low because of such a miss.
 *
 * The animation is cleared first so a queue never builds up behind it.
 *
 * Arguments (map Draw event):
 * 0: The map control <CONTROL>
 *
 * Return Value:
 * None
 *
 * Example:
 * _map ctrlAddEventHandler ["Draw", {_this call tacbft_devices_fnc_overlayFollow}]
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]]];

private _unit = call CBA_fnc_currentUnit;
if (isNull _unit) exitWith {};

(getPosVisual _unit) params ["_px", "_py"];
// The miss: the world under the rectangle's middle now, against the last aim -
// what the map shows is that aim's, whether the engine took it at once or for
// this frame. Under FOLLOW_MISS_MIN metres it is the man moving between frames.
private _rect = _map getVariable [QEGVAR(bft,mapRect), []];
private _last = _map getVariable [QGVAR(followAim), []];
private _missX = 0;
private _missY = 0;
if (count _rect >= 4 && {count _last >= 2}) then {
    _rect params ["_mx", "_my", "_mw", "_mh"];
    (_map ctrlMapScreenToWorld [_mx + _mw / 2, _my + _mh / 2]) params ["_cx", "_cy"];
    private _offX = _cx - (_last # 0);
    private _offY = _cy - (_last # 1);
    if (abs _offX >= FOLLOW_MISS_MIN || {abs _offY >= FOLLOW_MISS_MIN}) then {
        _missX = _offX;
        _missY = _offY;
        TRACE_2("overlayFollow miss",_missX,_missY);
    };
};
private _aim = [_px - _missX, _py - _missY, 0];
ctrlMapAnimClear _map;
_map ctrlMapAnimAdd [0, GVAR(phoneZoom), _aim];
ctrlMapAnimCommit _map;
_map setVariable [QGVAR(followAim), _aim];
