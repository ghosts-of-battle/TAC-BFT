#include "script_component.hpp"
/*
 * Author: YonV
 * One axis of a grid (FUNC(grid)): where each track starts and how long it
 * is. Fixed tracks ([GRID_UNITS, n]) take n design units; the gaps and the
 * padding take theirs; share tracks ([GRID_FR, n]) split what is left by
 * their n. A plain number is read as a share. Nothing goes below zero: when
 * the fixed tracks overfill the axis the shares get nothing.
 *
 * Arguments:
 * 0: Where the axis starts <NUMBER>
 * 1: The axis length <NUMBER>
 * 2: Length of one design unit on this axis <NUMBER>
 * 3: Tracks, each [GRID_FR, share] or [GRID_UNITS, units] or a share <ARRAY>
 * 4: Gap between tracks, design units <NUMBER>
 * 5: Padding at both ends, design units <NUMBER>
 *
 * Return Value:
 * [[start, length], ...] one per track <ARRAY>
 *
 * Example:
 * [0, 1, 0.001, [[GRID_UNITS, 120], [GRID_FR, 1]], 8, 8] call tacbft_tacpad_fnc_gridTracks
 *
 * Public: No
 */

params [["_start", 0, [0]], ["_length", 0, [0]], ["_unit", 0, [0]], ["_tracks", [], [[]]], ["_gap", 0, [0]], ["_pad", 0, [0]]];

private _count = count _tracks;
if (_count isEqualTo 0) exitWith {[]};

private _kinds = _tracks apply {
    if (_x isEqualType 0) then {[GRID_FR, _x max 0]} else {
        _x params [["_kind", GRID_FR, [""]], ["_n", 0, [0]]];
        [_kind, _n max 0]
    };
};
private _fixed = 2 * _pad * _unit + (_count - 1) * _gap * _unit;
private _shares = 0;
{
    _x params ["_kind", "_n"];
    if (_kind isEqualTo GRID_UNITS) then {_fixed = _fixed + _n * _unit} else {_shares = _shares + _n};
} forEach _kinds;
private _free = (_length - _fixed) max 0;

private _at = _start + _pad * _unit;
_kinds apply {
    _x params ["_kind", "_n"];
    private _len = [[0, _free * _n / _shares] select (_shares > 0), _n * _unit] select (_kind isEqualTo GRID_UNITS);
    private _track = [_at, _len];
    _at = _at + _len + _gap * _unit;
    _track
}
