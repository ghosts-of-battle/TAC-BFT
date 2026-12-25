#include "script_component.hpp"
/*
 * Author: YonV
 * A man's reach by radio, as three bars rising left to right (user,
 * 2026-12-24: "a little bar graph, just three preset positions"): the bars he
 * is reached with in the ink, the rest dim; all three red when he is out of
 * reach; all dim while it is not known yet. Only when the voice mod's addon
 * gives a reach (its spec's "reach", FUNC(radioRegister)); nothing otherwise.
 *
 * The bars are kept (QGVAR(reachRows)) and repainted by FUNC(reachTick)
 * every REACH_EVERY_S seconds while any is on screen.
 *
 * Arguments:
 * 0: Parent - a panel body or a controls group <CONTROL>
 * 1: Position [x, y, w, h], relative to the parent; w is REACH_W_PX wide <ARRAY>
 * 2: The man <OBJECT>
 *
 * Return Value:
 * The three bars, none without a reach <ARRAY>
 *
 * Example:
 * [_body, [_x, _y, REACH_W_PX * pixelW, _h], _unit] call tacbft_tacpad_fnc_reachBars
 *
 * Public: Yes
 */

params [["_parent", controlNull, [controlNull]], ["_rect", [0, 0, 0, 0], [[]], 4], ["_unit", objNull, [objNull]]];

if (isNull _parent || {isNull _unit} || {!("reach" in GVAR(radioSpec))}) exitWith {[]};
_rect params ["_x0", "_y0", "", "_h"];

private _barW = REACH_BAR_PX * pixelW;
private _step = _barW + REACH_GAP_PX * pixelW;
private _display = ctrlParent _parent;
private _bars = [];
for "_i" from 1 to REACH_BARS do {
    private _barH = _h * _i / REACH_BARS;
    private _bar = _display ctrlCreate [QGVAR(fill), -1, _parent];
    _bar ctrlSetPosition [_x0 + (_i - 1) * _step, _y0 + _h - _barH, _barW, _barH];
    _bar ctrlCommit 0;
    _bars pushBack _bar;
};
[_bars, _unit getVariable [QGVAR(reach), REACH_UNKNOWN]] call FUNC(reachPaint);

GVAR(reachRows) pushBack [_unit, _bars];
if (GVAR(reachPfh) < 0) then {
    GVAR(reachPfh) = [FUNC(reachTick), REACH_EVERY_S] call CBA_fnc_addPerFrameHandler;
    [FUNC(reachTick)] call CBA_fnc_execNextFrame;
};

_bars
