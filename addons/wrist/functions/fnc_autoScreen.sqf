#include "script_component.hpp"
/*
 * Author: YonV
 * Raises a screen by itself, and hands back (docs/DESIGN_WATCH.md section 5,
 * wristAutoScreen): Dive underwater, HALO in freefall or under a canopy, Nav
 * when a waypoint is set - strongest first. A screen comes up when its
 * condition starts, and the screen shown before returns when it ends. Off
 * while pinned, and per screen in the settings.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_wrist_fnc_autoScreen
 *
 * Public: No
 */

private _unit = ACE_player;
private _veh = vehicle _unit;
private _conditions = createHashMapFromArray [
    [SCREEN_DIVE, underwater _unit],
    [SCREEN_HALO, _veh isKindOf "ParachuteBase"
        || {_veh isEqualTo _unit && {!isTouchingGround _unit} && {((velocity _unit) select 2) < FREEFALL_VZ}}],
    [SCREEN_NAV, customWaypointPosition isNotEqualTo [] || {(missionNamespace getVariable [QEGVAR(draw,navTo), []]) isNotEqualTo []}]
];

// The dive clock runs from going under, on any screen.
if (_conditions get SCREEN_DIVE) then {
    if (GVAR(diveSince) < 0) then {GVAR(diveSince) = CBA_missionTime};
} else {
    GVAR(diveSince) = -1;
};

// The HALO arc runs from the height the fall began at (or the watch came up
// at, mid-fall), on any screen.
if (_conditions get SCREEN_HALO) then {
    if (GVAR(haloFrom) < 0) then {GVAR(haloFrom) = (getPos _veh) select 2};
} else {
    GVAR(haloFrom) = -1;
};

private _seen = GVAR(autoSeen);
GVAR(autoSeen) = _conditions;
if (GVAR(pinned)) exitWith {};

// The auto screen's condition ended: back to where it came from.
if (GVAR(autoActive) isNotEqualTo "" && {!(_conditions get GVAR(autoActive))}) then {
    private _back = GVAR(autoFrom);
    GVAR(autoActive) = "";
    GVAR(autoFrom) = "";
    [_back, false] call FUNC(setScreen);
};

private _screens = [] call FUNC(screens);
{
    if (_x isEqualTo GVAR(autoActive)) exitWith {};
    private _now = _conditions get _x;
    private _was = _seen getOrDefault [_x, false];
    if (_now && {!_was}
        && {_x in _screens}
        && {missionNamespace getVariable [format ["%1_%2", QGVAR(auto), _x], true]}) exitWith {
        if (GVAR(autoActive) isEqualTo "") then {GVAR(autoFrom) = GVAR(screen)};
        GVAR(autoActive) = _x;
        [_x, false] call FUNC(setScreen);
    };
} forEach WRIST_AUTO_SCREENS;
