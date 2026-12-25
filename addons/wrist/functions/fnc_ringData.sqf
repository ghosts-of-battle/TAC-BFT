#include "script_component.hpp"
/*
 * Author: YonV
 * What the ring shows (docs/DESIGN_WATCH.md section 3b, "The ring"):
 *
 * - your heading, which turns the ring
 * - a blue dot per waypoint, up to four (map waypoint, then the group's), at
 *   its bearing; the "Ring: waypoints" setting turns them off
 *
 * Bearings are relative to your heading, from where you stand.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * [heading, waypoints [[relative bearing, distance], ...]] <ARRAY>
 *
 * Example:
 * ([] call tacbft_wrist_fnc_ringData) params ["_heading", "_waypoints"]
 *
 * Public: No
 */

private _heading = getDir ACE_player;
private _pos = getPosASL ACE_player;

private _fnc_rel = {
    params ["_at"];
    [((_pos getDir _at) - _heading + FULL_TURN) % FULL_TURN, _pos distance2D _at]
};

private _waypoints = [];
if (GVAR(ringWaypoints)) then {
    _waypoints = (([] call FUNC(waypoints)) select [0, RING_DOTS_MAX]) apply {[_x select 1] call _fnc_rel};
};

[_heading, _waypoints]
