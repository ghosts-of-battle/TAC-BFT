#include "script_component.hpp"
/*
 * Author: YonV
 * Starts the open radio board's watch: every RADIO_REFRESH_S the radios are
 * read, and the board is drawn again when they differ from what it shows. It
 * holds while the pointer is on the board (FUNC(appIdle)) or a box is being
 * typed in, and ends itself when the board is no longer the open app.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_tacpad_fnc_radioRefresh
 *
 * Public: No
 */

if (GVAR(radioWatch) >= 0) exitWith {};

GVAR(radioWatch) = [{
    params ["", "_handle"];
    private _app = GVAR(radioSpec) get "app";
    if ((uiNamespace getVariable [QGVAR(appCurrent), ""]) isNotEqualTo _app || {isNull (uiNamespace getVariable [QGVAR(radioBody), controlNull])}) exitWith {
        [_handle] call CBA_fnc_removePerFrameHandler;
        GVAR(radioWatch) = -1;
    };
    if !([] call FUNC(appIdle)) exitWith {};
    private _focus = focusedCtrl HOST_DISPLAY;
    if (!isNull _focus && {ctrlType _focus isEqualTo RADIO_CT_EDIT} && {ctrlText _focus isNotEqualTo ""}) exitWith {};
    if (str ([] call (GVAR(radioSpec) get "read")) isEqualTo GVAR(radioSeen)) exitWith {};
    [] call FUNC(radioKeepScroll);
    [_app] call FUNC(openApp);
}, RADIO_REFRESH_S] call CBA_fnc_addPerFrameHandler;
