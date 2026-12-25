#include "script_component.hpp"
/*
 * Author: YonV
 * Colours a man's three reach bars (FUNC(reachBars)) for a level: that many in
 * the ink and the rest dim; REACH_OUT all red; REACH_UNKNOWN all dim.
 *
 * Arguments:
 * 0: The bars, shortest first <ARRAY>
 * 1: Level - REACH_UNKNOWN, REACH_OUT or 1 to REACH_BARS <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_bars, 2] call tacbft_tacpad_fnc_reachPaint
 *
 * Public: No
 */

params [["_bars", [], [[]]], ["_level", REACH_UNKNOWN, [0]]];

private _ink = ["ink"] call FUNC(theme);
private _dim = ["dim"] call FUNC(theme);
private _out = _level isEqualTo REACH_OUT;
{
    _x ctrlSetBackgroundColor ([[_dim, _ink] select (_forEachIndex < _level), REACH_OUT_RGBA] select _out);
} forEach _bars;
