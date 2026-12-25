#include "script_component.hpp"
/*
 * Author: YonV
 * The panel's one refresh loop: it redraws every few seconds while the panel
 * is open, but never under the cursor or while a box has the keyboard, so a
 * press or a half-typed line is never deleted. It also asks for the picked
 * man's FPS now and then. It stops when the panel closes.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_app_adminpanel_fnc_refreshStart
 *
 * Public: No
 */

if (GVAR(refreshPFH) >= 0) exitWith {};

GVAR(refreshPFH) = [{
    params ["", "_handle"];

    if !([APP_ID] call EFUNC(tacpad,appAlive)) exitWith {
        [_handle] call CBA_fnc_removePerFrameHandler;
        GVAR(refreshPFH) = -1;
    };
    [] call FUNC(drawListUpdate);

    if (!isNull GVAR(target) && {(CBA_missionTime - GVAR(fpsAsked)) > FPS_ASK_PERIOD}) then {
        GVAR(fpsAsked) = CBA_missionTime;
        ["fps", GVAR(target)] call FUNC(act);
    };

    private _display = HOST_DISPLAY;
    if (isNull _display) exitWith {};
    private _focus = focusedCtrl _display;
    private _groups = uiNamespace getVariable [QGVAR(groups), []];
    if (!isNull _focus && {(ctrlParentControlsGroup _focus) in _groups || {(ctrlParentControlsGroup (ctrlParentControlsGroup _focus)) in _groups}}) exitWith {};
    getMousePosition params ["_mx", "_my"];
    private _under = _groups findIf {
        (ctrlPosition _x) params ["_x0", "_y0", "_w", "_h"];
        _mx >= _x0 && {_mx <= _x0 + _w && _my >= _y0 && _my <= _y0 + _h}
    };
    if (_under >= 0) exitWith {};
    [APP_ID] call EFUNC(tacpad,openApp);
}, REFRESH_PERIOD, []] call CBA_fnc_addPerFrameHandler;
