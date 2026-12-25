#include "script_component.hpp"
/*
 * Author: YonV
 * The radial wheel's segment under the mouse (FUNC(radialOpen)): on the ring,
 * or within RADIAL_SLACK_PX outside it, the segment whose slice the mouse is
 * in - segment 0 centred at the top, the rest clockwise, as the ring art is
 * cut. In the hole or beyond the slack it is none.
 *
 * Arguments:
 * 0: The wheel's group <CONTROL>
 *
 * Return Value:
 * Segment index, -1 for none <NUMBER>
 *
 * Example:
 * [_group] call tacbft_tacpad_fnc_radialPick
 *
 * Public: No
 */

params [["_group", controlNull, [controlNull]]];

if (isNull _group) exitWith {-1};
private _count = count (_group getVariable [QGVAR(radialItems), []]);
if (_count isEqualTo 0) exitWith {-1};
(_group getVariable [QGVAR(radialCentre), [0, 0]]) params ["_cx", "_cy"];
private _scale = GVAR(uiScale);
getMousePosition params ["_mouseX", "_mouseY"];

// In screen pixels at UI scale 1, the unit the ring is sized in.
private _dx = (_mouseX - _cx) / pixelW / _scale;
private _dy = (_mouseY - _cy) / pixelH / _scale;
private _r = sqrt (_dx ^ 2 + _dy ^ 2);
if (_r < RADIAL_INNER_PX || {_r > RADIAL_OUTER_PX + RADIAL_SLACK_PX}) exitWith {-1};

// Degrees clockwise from the top, 0 to 360.
private _turn = ((_dy atan2 _dx) + 450) mod 360;
(round (_turn * _count / 360)) mod _count
