#include "script_component.hpp"
/*
 * Author: YonV
 * Where a group's mark goes: on its leader or in the middle of the men near him
 * (trackingMode), then held back by the lag (trailingMode). The lag works on the
 * last trailingCount spots, kept on the group on this machine only.
 *
 * Arguments:
 * 0: Group with at least one man <GROUP>
 *
 * Return Value:
 * Position, 2D <ARRAY>
 *
 * Example:
 * [group player] call tacbft_bft_fnc_groupSpot
 *
 * Public: No
 */

params [["_group", grpNull, [grpNull]]];

private _leader = leader _group;
private _spot = getPosATL _leader;

if (GVAR(trackingMode) isEqualTo TRACKING_MIDDLE) then {
    private _near = units _group select {(_x distance2D _leader) <= GROUP_SPREAD_M};
    private _sum = [0, 0, 0];
    {_sum = _sum vectorAdd getPosATL _x} forEach _near;
    _spot = _sum vectorMultiply (1 / (count _near max 1));
};
_spot set [2, 0];

if (GVAR(trailingMode) isEqualTo LAG_NONE) exitWith {_spot select [0, 2]};

// Oldest first.
private _trail = _group getVariable [QGVAR(trail), []];
_trail pushBack _spot;
_trail deleteRange [0, (count _trail - round GVAR(trailingCount)) max 0];
_group setVariable [QGVAR(trail), _trail];

if (GVAR(trailingMode) isEqualTo LAG_DELAYED) exitWith {(_trail select 0) select [0, 2]};

// Smoothed: every step ages what is already summed, so the newest counts most.
private _sum = [0, 0, 0];
private _share = 0;
{
    _sum = (_sum vectorMultiply GVAR(trailingWeight)) vectorAdd _x;
    _share = _share * GVAR(trailingWeight) + 1;
} forEach _trail;
(_sum vectorMultiply (1 / _share)) select [0, 2]
