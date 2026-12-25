#include "script_component.hpp"
/*
 * Author: YonV
 * Asks the voice mod's addon the reach of every man whose bars are on screen
 * (FUNC(reachBars)) and repaints them. Every REACH_EVERY_S seconds, never per
 * frame; bars gone with a redraw or a closed screen are dropped, and with none
 * left the timer stops.
 *
 * The spec's "reach" is called with [men] and gives a level for each, in
 * order: REACH_UNKNOWN, REACH_OUT, 1 to REACH_BARS, or REACH_KEEP for the last
 * one given. A level is kept on the man, on this machine only.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_tacpad_fnc_reachTick
 *
 * Public: No
 */

GVAR(reachRows) = GVAR(reachRows) select {
    _x params ["_unit", "_bars"];
    !isNull _unit && {!isNull (_bars select 0)}
};
if (GVAR(reachRows) isEqualTo []) exitWith {
    if (GVAR(reachPfh) >= 0) then {
        [GVAR(reachPfh)] call CBA_fnc_removePerFrameHandler;
        GVAR(reachPfh) = -1;
    };
};

private _reach = GVAR(radioSpec) getOrDefault ["reach", {}];
private _units = [];
{_units pushBackUnique (_x select 0)} forEach GVAR(reachRows);

private _levels = [_units] call _reach;
if (isNil "_levels" || {!(_levels isEqualType [])} || {count _levels != count _units}) exitWith {};
{
    private _level = _levels select _forEachIndex;
    if (_level isEqualType 0 && {_level isNotEqualTo REACH_KEEP}) then {
        _x setVariable [QGVAR(reach), _level];
    };
} forEach _units;

{
    _x params ["_unit", "_bars"];
    [_bars, _unit getVariable [QGVAR(reach), REACH_UNKNOWN]] call FUNC(reachPaint);
} forEach GVAR(reachRows);
