#include "script_component.hpp"
/*
 * Author: YonV
 * Whether the bar is up: the tablet is open and the bar has been drawn into
 * its DRAW flyout (tacbft_devices_fnc_mfFlyout), or a list host (HOST_LIST:
 * the ATAK) has it in its pane - the bar marks the display it is drawn on.
 * Everywhere else the MARK card works as it always has.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Up <BOOL>
 *
 * Example:
 * [] call tacbft_draw_fnc_barActive
 *
 * Public: Yes
 */

private _display = uiNamespace getVariable [QEGVAR(devices,display), displayNull];
// The DRAW tool's flyout (tacbft_devices_fnc_mfFlyout) takes barUp down
// again when it closes.
if (!isNull _display && {_display getVariable [QEGVAR(devices,mapFirst), false]} && {_display getVariable [QGVAR(barUp), false]}) exitWith {true};
private _host = HOST_DISPLAY;
HOST_LIST && {!isNull _host} && {_host getVariable [QGVAR(barUp), false]}
