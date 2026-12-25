#include "script_component.hpp"
/*
 * Author: YonV
 * Keeps the player's nav route - the points still ahead, in order - and from
 * it the point he is going to now (tacbft_draw_navTo), which the tablet's map,
 * the wrist and the phone read. The tick that moves on from a point reached
 * (FUNC(navTick)) runs while there is a route.
 *
 * Arguments:
 * 0: Points ahead: units or [x, y], [] to end nav <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [[_posA, _posB]] call tacbft_draw_fnc_navStore
 *
 * Public: No
 */

params [["_route", [], [[]]]];

GVAR(navRoute) = _route;
private _was = GVAR(navTo);
GVAR(navTo) = _route param [0, []];
if (_route isNotEqualTo [] && GVAR(navPFH) < 0) then {
    GVAR(navPFH) = [{[] call FUNC(navTick)}, NAV_TICK] call CBA_fnc_addPerFrameHandler;
};
if (_route isEqualTo [] && GVAR(navPFH) >= 0) then {
    [GVAR(navPFH)] call CBA_fnc_removePerFrameHandler;
    GVAR(navPFH) = -1;
};
if (_was isNotEqualTo GVAR(navTo)) then {[QGVAR(navChanged), [GVAR(navTo)]] call CBA_fnc_localEvent};
[] call FUNC(barRedraw);
