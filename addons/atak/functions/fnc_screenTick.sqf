#include "script_component.hpp"
/*
 * Author: YonV
 * The full screen's tick: the live parts (FUNC(chromeTick)), the open NAV panel
 * redrawn, its notification place kept, the night frame at dusk and dawn - and
 * the screen closed when the ATAK is no longer carried or the player is dead.
 *
 * Arguments:
 * 0: The full screen <DISPLAY>
 * 1: Handle <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [FUNC(screenTick), TICK, _display] call CBA_fnc_addPerFrameHandler
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]], ["_handle", -1, [0]]];

if (isNull _display) exitWith {[_handle] call CBA_fnc_removePerFrameHandler};
// The handheld's full screen goes with the handheld (FUNC(bmsOpen)).
private _carried = [[] call FUNC(carried), [] call EFUNC(devices,overlayItem)] select GVAR(bms);
if (_carried isEqualTo "" || {!alive player}) exitWith {_display closeDisplay 0};

// The colours or sizes changed (SETTINGS > COLOUR): the buttons drawn again,
// and the open panel with them.
private _key = [] call FUNC(chromeKey);
if (_key isNotEqualTo (_display getVariable [QGVAR(chromeKey), []])) then {
    _display setVariable [QGVAR(chromeKey), _key];
    private _notify = [_display, _display getVariable [QGVAR(rect), [0, 0, 0, 0]], true, _display getVariable [QGVAR(frame), ""], _display getVariable [QGVAR(hole), []]] call FUNC(chrome);
    _display setVariable [QGVAR(notifyRect), _notify];
    private _open = GVAR(panel);
    if (_open isNotEqualTo "") then {
        [_display, ""] call FUNC(panel);
        [_display, _open, false] call FUNC(panel);
    };
    // An open app is drawn again too: the new buttons were made after it,
    // and the last made sits on top.
    private _app = uiNamespace getVariable [QEGVAR(tacpad,appCurrent), ""];
    if (_app isNotEqualTo "") then {[_app] call EFUNC(tacpad,openApp)};
};
[_display] call FUNC(chromeTick);
(_display displayCtrl IDC_HOST_MAP) setVariable [QEGVAR(bft,kindFills), MARK_FILLS_SCREEN];
missionNamespace setVariable [QEGVAR(devices,notifyRect), _display getVariable [QGVAR(notifyRect), []]];
if (GVAR(panel) isEqualTo "nav") then {[_display, "nav", false] call FUNC(panel)};

private _frameCtrl = _display displayCtrl IDC_FRAME;
private _texture = [configFile >> "CfgTacbftDevices" >> (_display getVariable [QGVAR(frame), ""])] call EFUNC(devices,frameTexture);
if (_texture isNotEqualTo ctrlText _frameCtrl) then {_frameCtrl ctrlSetText _texture};
