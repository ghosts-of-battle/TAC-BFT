#include "script_component.hpp"
/*
 * Author: YonV
 * The full screen has gone: the shell's host handed back, the open panel's
 * tool stopped, TAC//C2's squad-only view lifted, the notification place
 * given up. The walking view comes back on its next tick.
 *
 * Arguments:
 * 0: The dialog's display <DISPLAY>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]]];

if (GVAR(panel) isNotEqualTo "") then {[_display, ""] call FUNC(panel)};
if (GVAR(screenPFH) isNotEqualTo -1) then {
    [GVAR(screenPFH)] call CBA_fnc_removePerFrameHandler;
    GVAR(screenPFH) = -1;
};
[] call EFUNC(tacpad,close);
[] call EFUNC(tacpad,setHost);
uiNamespace setVariable [QEGVAR(tacpad,paneHandler), {}];
if (!isNil QEFUNC(draw,rbClearTemp)) then {[] call EFUNC(draw,rbClearTemp)};
EGVAR(tacpad,mapOnly) = false;
EGVAR(tacpad,paneList) = false;
missionNamespace setVariable [QEGVAR(c2,viewForced), ""];
missionNamespace setVariable [QEGVAR(tacpad_apps,settingsAlone), false];
missionNamespace setVariable [QEGVAR(devices,notifyRect), []];
uiNamespace setVariable [QGVAR(screen), displayNull];
// Nothing held as it closes: a key let go after this is not seen here.
if (!isNil QEFUNC(devices,altTrack)) then {
    [[displayNull, 0, false, false, false], false] call EFUNC(devices,altTrack);
};
GVAR(up) = false;
GVAR(bms) = false;
GVAR(bmsPortrait) = false;
