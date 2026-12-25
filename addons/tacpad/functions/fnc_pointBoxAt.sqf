#include "script_component.hpp"
/*
 * Author: YonV
 * Where the tapped-point box stands: on the left of the map, just above the
 * squad's name key, or on the map's foot when there is no key (user,
 * 2026-12-24: "put them on the left hand side of the screen, maybe right
 * above the squad names"; "above that should be the where I'm pointing box").
 * Used by the radial's box (FUNC(radialOpen)) and the box under the mouse
 * (FUNC(pointBox)).
 *
 * Arguments:
 * 0: The map <CONTROL>
 * 1: The box's group rectangle on the screen [x, y, w, h] (the map's place) <ARRAY>
 * 2: Box width <NUMBER>
 * 3: Box height <NUMBER>
 * 4: Gaps [x, y] <ARRAY>
 *
 * Return Value:
 * [x, y] in the group's coordinates <ARRAY>
 *
 * Example:
 * [_map, [_mx, _my, _mw, _mh], _boxW, _boxH, [_gapX, _gapY]] call tacbft_tacpad_fnc_pointBoxAt
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]], ["_rect", [0, 0, 0, 0], [[]], 4], ["_boxW", 0, [0]], ["_boxH", 0, [0]], ["_gaps", [0, 0], [[]], 2]];
_rect params ["_mx", "_my", "_mw", "_mh"];
_gaps params ["_gapX", "_gapY"];

// The map's own coordinates (its parent group's) to the group's.
(ctrlPosition _map) params ["_ownX", "_ownY"];
private _dx = _mx - _ownX;
private _dy = _my - _ownY;

// Where the map really stands (its declared place can be 0 x 0), and the
// left edge a host keeps clear (the ATAK's buttons).
private _at = _map getVariable [QEGVAR(bft,mapRect), ctrlPosition _map];
_at params ["_ax", "_ay", "", "_ah"];
private _left = ((_ax max ((ctrlParent _map) getVariable [QEGVAR(bft,memberKeyLeft), _ax])) + _dx - _mx) + _gapX;
private _foot = (_ay + _ah) + _dy - _my - _gapY;

private _key = _map getVariable [QEGVAR(bft,memberKeyCtrl), controlNull];
if (!isNull _key && {ctrlShown _key}) then {
    (ctrlPosition _key) params ["_kx", "_ky"];
    _left = _kx + _dx - _mx;
    _foot = _ky + _dy - _my - _gapY;
};
[(_left min (_mw - _boxW)) max 0, ((_foot - _boxH) max _gapY) min (_mh - _boxH)]
