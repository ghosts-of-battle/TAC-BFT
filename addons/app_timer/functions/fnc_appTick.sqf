#include "script_component.hpp"
/*
 * Author: YonV
 * Keeps the TIMER page's live lines (FUNC(live)) and starts its tick: every
 * second the next values go into the same lines in place
 * (EFUNC(tacpad,liveApply)); the page is built again only when its shape has
 * changed and the pointer is off it. One tick for both layouts FUNC(app)
 * draws, the tablet's and the list host's.
 *
 * Arguments:
 * 0: The app's group <CONTROL>
 * 1: The shape the page was built for <ARRAY>
 * 2: The live lines, [[controls], [text args]] each <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_group, _shape, _entries] call tacbft_app_timer_fnc_appTick
 *
 * Public: No
 */

params [["_group", controlNull, [controlNull]], ["_shape", [], [[]]], ["_entries", [], [[]]]];

[_group, _shape, _entries] call EFUNC(tacpad,liveStore);

// A screen showing clocks has to keep up with them or it is a photograph of
// them - in place, every second.
private _existing = uiNamespace getVariable [QGVAR(timerPFH), -1];
if (_existing >= 0) then {
    [_existing] call CBA_fnc_removePerFrameHandler;
};

uiNamespace setVariable [QGVAR(timerPFH), [{
    params ["", "_handle"];

    // TWO QUESTIONS, NOT ONE. "Is this app still open" decides whether the loop
    // lives; "is the pointer off it" decides whether it may REBUILD. A rebuild
    // deletes and recreates every control on the screen, and a control deleted
    // between the press and the release never raises a click - see
    // EFUNC(tacpad,appIdle). Writing the next values into the same lines
    // deletes nothing, so that goes ahead wherever the pointer is.
    if !(["timer"] call EFUNC(tacpad,appAlive)) exitWith {
        [_handle] call CBA_fnc_removePerFrameHandler;
        uiNamespace setVariable [QGVAR(timerPFH), -1];
    };

    private _group = uiNamespace getVariable [QEGVAR(tacpad,appGroup), controlNull];
    if (([_group] + ([] call FUNC(live))) call EFUNC(tacpad,liveApply)) exitWith {};

    if !([] call EFUNC(tacpad,appIdle)) exitWith {};
    ["timer"] call EFUNC(tacpad,openApp);
}, 1, []] call CBA_fnc_addPerFrameHandler];
