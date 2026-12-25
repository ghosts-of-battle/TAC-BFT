#include "script_component.hpp"
/*
 * Author: YonV
 * Opens the bar from elsewhere - the C2 app's MAP AND DRAW tab: opens the
 * tablet's DRAW flyout, where the bar is, with the DRAW tool asked for.
 *
 * Arguments:
 * 0: DRAW tool <STRING> (optional, default TOOL_LINE)
 *
 * Return Value:
 * Opened <BOOL>
 *
 * Example:
 * ["LINE"] call tacbft_draw_fnc_openBar
 *
 * Public: Yes
 */

params [["_tool", TOOL_LINE, [""]]];

private _display = uiNamespace getVariable [QEGVAR(devices,display), displayNull];
if (isNull _display || {(_display getVariable [QEGVAR(devices,deviceClass), ""]) isNotEqualTo DEVICE_FULL}) exitWith {
    [NOTE_TITLE, "The draw bar is on the tablet's BFT view.", NOTE_WARN] call EFUNC(notify,notify);
    false
};
[] call FUNC(barReset);
["tool", [TOOL_LINE, _tool] select (_tool in TOOLS_DRAW)] call FUNC(barSet);
if (!isNil QEFUNC(tacpad,appClose)) then {[] call EFUNC(tacpad,appClose)};
// The bar is MAP FIRST's DRAW flyout: the tablet opens it (tacbft_devices).
if !([] call FUNC(barActive)) then {[QGVAR(barWanted), []] call CBA_fnc_localEvent};
true
