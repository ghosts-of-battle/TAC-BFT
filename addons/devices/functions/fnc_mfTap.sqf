#include "script_component.hpp"
/*
 * Author: YonV
 * A tap on MAP FIRST's map: opens the tap wheel there (2026-12-24; the
 * wheel's DETAILS opens the drawer) and closes the drawer. Not while a tool is
 * waiting for a press (quick drop, a range and bearing end, a nav target), the
 * draw bar is up, or the press opened or closed the radial menu.
 *
 * Arguments (MouseButtonClick event):
 * 0: The map <CONTROL>
 * 1: Button <NUMBER>
 * 2: x <NUMBER>
 * 3: y <NUMBER>
 * 4: Shift <BOOL>
 * 5: Ctrl <BOOL>
 * 6: Alt <BOOL>
 *
 * Return Value:
 * None
 *
 * Example:
 * _map ctrlAddEventHandler ["MouseButtonClick", {_this call tacbft_devices_fnc_mfTap}]
 *
 * Public: No
 */

params ["_map", "_button", "_mx", "_my", "_shift", "_ctrl", "_alt"];

if (_button isNotEqualTo 0 || _shift || _ctrl || _alt || {[] call EFUNC(tacpad,radialBusy)}) exitWith {};
// An app that holds the map (the admin panel) takes its presses.
if ((uiNamespace getVariable [QEGVAR(tacpad,appMapClaim), ""]) isNotEqualTo "") exitWith {};
if (!isNil QEFUNC(draw,barActive) && {[] call EFUNC(draw,barActive)}) exitWith {};
if ((uiNamespace getVariable [QEGVAR(draw,quickArmed), 0]) isNotEqualTo 0
    || {uiNamespace getVariable [QEGVAR(draw,navDragged), false]}
    || {(uiNamespace getVariable [QEGVAR(draw,rbArm), false]) isNotEqualTo false}
    || {uiNamespace getVariable [QEGVAR(draw,navArm), false]}) exitWith {};

// THE TAP WHEEL (user, 2026-12-24: "get rid of that menu and replace it with
// a radial", on the BMS and the ATAK device): a tap closes the drawer and
// opens the wheel there; the wheel's DETAILS item opens the drawer.
[ctrlParent _map, createHashMap] call FUNC(mfDetails);
[_map, [_mx, _my]] call EFUNC(tacpad,radialOpen);
