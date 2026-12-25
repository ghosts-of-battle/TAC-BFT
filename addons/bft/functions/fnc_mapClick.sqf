#include "script_component.hpp"
/*
 * Author: YonV
 * A left click on a device's map (MouseButtonClick; not the game's own map):
 * any open icon menu closes; the click opens the tap wheel there (2026-12-24;
 * the track menu only without the shell). Clicks with Shift, Ctrl or Alt are the map's
 * own and are left alone.
 *
 * Arguments:
 * 0: Map control <CONTROL>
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
 * _map ctrlAddEventHandler ["MouseButtonClick", {_this call tacbft_bft_fnc_mapClick}]
 *
 * Public: No
 */

params ["_map", "_button", "_mx", "_my", "_shift", "_ctrl", "_alt"];

if (_button isNotEqualTo 0 || _shift || _ctrl || _alt) exitWith {};
// An app that holds the map (the admin panel) takes its presses.
if ((uiNamespace getVariable [QEGVAR(tacpad,appMapClaim), ""]) isNotEqualTo "") exitWith {};
// A press the draw bar is using (a line, a shape, a graphic, a drag) is not
// a tap on a track (tacbft_draw, DESIGN_BFT_UI.md section 14).
if (!isNil QEFUNC(draw,barBusy) && {[] call EFUNC(draw,barBusy)}) exitWith {};
// A press an armed quick drop puts its mark on (tacbft_draw_fnc_quickClick).
if ((uiNamespace getVariable [QEGVAR(draw,quickArmed), 0]) isNotEqualTo 0) exitWith {};
// What the tablet's own tap (tacbft_devices_fnc_mfTap) leaves to the map's
// tools, the same on the ATAK's map, which has this tap (user, 2026-12-24:
// "the draw app ... doesn't work", "Map tools, totally useless"): with the
// draw card up every press is its own - a MARKER press too, which barBusy
// does not count; a range line or NAV taking points, a NAV point dragged; a
// map tool running (tacbft_maptools).
if (!isNil QEFUNC(draw,barActive) && {[] call EFUNC(draw,barActive)}) exitWith {};
if ((uiNamespace getVariable [QEGVAR(draw,rbArm), false]) isNotEqualTo false
    || {uiNamespace getVariable [QEGVAR(draw,navArm), false]}
    || {uiNamespace getVariable [QEGVAR(draw,navDragged), false]}
    || {(missionNamespace getVariable [QEGVAR(maptools,tool), ""]) isNotEqualTo ""}) exitWith {};
// The release of a press that opened or closed the radial menu is not a tap
// (tacbft_tacpad_fnc_radialBusy).
if (!isNil QEFUNC(tacpad,radialBusy) && {[] call EFUNC(tacpad,radialBusy)}) exitWith {};
// A map whose taps open a details drawer (MAP FIRST) has no tap menu.
if (_map getVariable [QEGVAR(tacpad,tapDetails), false]) exitWith {};
[] call FUNC(menuClose);
if (!GVAR(on)) exitWith {};

// THE TAP WHEEL (user, 2026-12-24: "when you click on a spot on the map or an
// icon, it brings up a menu. I want to get rid of that menu and replace it
// with a radial"): a tap on a track or on bare map opens the wheel there
// (tacbft_tacpad_fnc_radialOpen), the same one a held press opens. The old
// track menu is left only for a build without the shell.
if (!isNil QEFUNC(tacpad,radialOpen)) exitWith {[_map, [_mx, _my]] call EFUNC(tacpad,radialOpen)};
private _hit = [_map, [_mx, _my]] call FUNC(hitTest);
if (_hit isEqualTo []) exitWith {};
[_map, _hit, [_mx, _my]] call FUNC(menuOpen);
