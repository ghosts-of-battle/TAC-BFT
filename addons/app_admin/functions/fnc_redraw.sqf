#include "script_component.hpp"
/*
 * Author: YonV
 * Draws the ADMINS page again the next frame, its list where it was scrolled
 * to. Nothing when SETTINGS > ADMIN > ADMINS is not what is open.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_app_admin_fnc_redraw
 *
 * Public: No
 */

if ((uiNamespace getVariable [QEGVAR(tacpad,appCurrent), ""]) isNotEqualTo "settings") exitWith {};
if (EGVAR(tacpad_apps,settingsSection) isNotEqualTo PAGE_ID_ADMINS) exitWith {};

private _pane = uiNamespace getVariable [QGVAR(listPane), controlNull];
if (!isNull _pane) then {
    GVAR(listScroll) = ((ctrlScrollValues _pane) param [0, 0]) max 0;
};

[{["settings", [_this]] call EFUNC(tacpad,openApp)}, PAGE_ID_ADMINS] call CBA_fnc_execNextFrame;
