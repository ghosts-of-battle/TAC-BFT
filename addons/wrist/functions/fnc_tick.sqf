#include "script_component.hpp"
/*
 * Author: YonV
 * The watch's refresh, every WRIST_TICK seconds while it is up: hides it when
 * it may no longer show (the item left the slot, death, a full-screen device,
 * the mission's watch off), raises and hands back auto screens, and redraws.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [tacbft_wrist_fnc_tick, 0.2] call CBA_fnc_addPerFrameHandler
 *
 * Public: No
 */

if (GVAR(state) isEqualTo STATE_DOWN) exitWith {[] call FUNC(hide)};
if !([] call FUNC(canShow)) exitWith {
    [] call FUNC(hide);
    GVAR(swallowUp) = false;
};

// A screen that left the cycle (the phone dropped: Squad and Net go).
if !(GVAR(screen) in ([] call FUNC(screens))) then {
    [GVAR(screen), false] call FUNC(setScreen);
};

[] call FUNC(autoScreen);
[] call FUNC(render);
