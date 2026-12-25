#include "script_component.hpp"
/*
 * Author: YonV
 * NAV's TO COCKPIT: puts the route into the H-60's flight computer, a waypoint per
 * point, and selects the first. A point that is there already is not added twice.
 *
 * Hatchet keeps its waypoints in the ACE MicroDAGR's list, so it needs that.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Waypoints added <NUMBER>
 *
 * Example:
 * [] call tacbft_hatchet_fnc_route
 *
 * Public: No
 */

if (isNull ([] call FUNC(aircraft))) exitWith {0};
if (isNil "ace_microdagr_fnc_deviceGetWaypoints") exitWith {
    [NOTE_TITLE, "The flight computer needs ACE's MicroDAGR."] call EFUNC(notify,notify);
    0
};

private _added = 0;
private _first = "";
{
    private _at = [_x] call EFUNC(draw,rbPos);
    if (_at isEqualTo []) then {continue};
    private _name = format ["BFT %1", [_at] call EFUNC(devices,overlayGrid)];
    if (_first isEqualTo "") then {_first = _name};
    if ([FN_WAYPOINT_HAS, [_name]] call FUNC(run)) then {continue};
    [FN_WAYPOINT_ADD, [_name, [_at # 0, _at # 1, getTerrainHeightASL _at], _name]] call FUNC(run);
    _added = _added + 1;
} forEach EGVAR(draw,navRoute);
if (_first isNotEqualTo "") then {[FN_WAYPOINT_SELECT, [player, _first]] call FUNC(run)};
[NOTE_TITLE, format ["Waypoints sent: %1", _added]] call EFUNC(notify,notify);
_added
