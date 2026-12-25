#include "script_component.hpp"
/*
 * Author: YonV
 * The waypoints the watch knows, in order: the tablet's NAV TO target, your own map waypoint, then your
 * group's from its current waypoint on (docs/DESIGN_WATCH.md section 3b,
 * "Map waypoint, then the group's"). The Nav screen and the ring's blue dots
 * both read this.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * [[name, position], ...] <ARRAY>
 *
 * Example:
 * private _wps = [] call tacbft_wrist_fnc_waypoints
 *
 * Public: No
 */

private _out = [];
// The tablet's NAV TO target first (TAC-BFT docs/new/PLAN_ATAK_STYLE.md step 8),
// where it is now - a unit's follows him.
private _nav = missionNamespace getVariable [QEGVAR(draw,navTo), []];
if (_nav isNotEqualTo [] && {!isNil QEFUNC(draw,rbPos)}) then {
    private _at = [_nav] call EFUNC(draw,rbPos);
    if (_at isNotEqualTo []) then {_out pushBack [NAV_TARGET_NAME, _at + [0]]};
};
if (customWaypointPosition isNotEqualTo []) then {
    _out pushBack [WAYPOINT_NAME, customWaypointPosition];
};

private _group = group ACE_player;
for "_i" from (currentWaypoint _group) to (count waypoints _group - 1) do {
    private _wp = waypointPosition [_group, _i];
    if (_wp isEqualTo [0, 0, 0]) then {continue};
    private _desc = waypointDescription [_group, _i];
    _out pushBack [[toUpper _desc, format ["WP %1", _i]] select (_desc isEqualTo ""), _wp];
};

_out
