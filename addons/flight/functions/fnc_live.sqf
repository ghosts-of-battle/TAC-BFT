#include "script_component.hpp"
/*
 * Author: YonV
 * Keeps a flight page live: it is drawn again every LIVE_PERIOD s while it is the
 * open app and the pointer is off it. One loop for all five, started once.
 *
 * Arguments:
 * 0: App id <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["airtask"] call tacbft_flight_fnc_live
 *
 * Public: No
 */

params [["_app", "", [""]]];

GVAR(liveApp) = _app;
if (GVAR(livePFH) >= 0) exitWith {};
GVAR(livePFH) = [{
    params ["", "_handle"];
    if !([GVAR(liveApp)] call EFUNC(tacpad,appAlive)) exitWith {
        [_handle] call CBA_fnc_removePerFrameHandler;
        GVAR(livePFH) = -1;
    };
    if !([] call EFUNC(tacpad,appIdle)) exitWith {};
    [GVAR(liveApp)] call EFUNC(tacpad,openApp);
}, LIVE_PERIOD, []] call CBA_fnc_addPerFrameHandler;
