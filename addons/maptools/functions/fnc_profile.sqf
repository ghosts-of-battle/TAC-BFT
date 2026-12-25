#include "script_component.hpp"
/*
 * Author: YonV
 * The ground's height along an LOS line, for the profile drawn under it
 * (FUNC(drawProfile); user, 2026-12-24: a height strip under the line that
 * shows where the view is blocked). PROFILE_SAMPLES heights from the first
 * point to the second, and the sight line's two ends at the LOS heights
 * (VS_EYE, VS_TARGET).
 *
 * Arguments:
 * 0: From, world position <ARRAY>
 * 1: To, world position <ARRAY>
 *
 * Return Value:
 * 0: Ground heights ASL, from first to last <ARRAY>
 * 1: Eye ASL at the first point <NUMBER>
 * 2: Target ASL at the second <NUMBER>
 *
 * Example:
 * ([_from, _to] call tacbft_maptools_fnc_profile) params ["_heights", "_eye", "_target"]
 *
 * Public: No
 */

params [["_from", [], [[]]], ["_to", [], [[]]]];

if (count _from < 2 || {count _to < 2}) exitWith {[[], 0, 0]};

private _a = [_from select 0, _from select 1, 0];
private _step = ([_to select 0, _to select 1, 0] vectorDiff _a) vectorMultiply (1 / (PROFILE_SAMPLES - 1));

private _heights = [];
for "_i" from 0 to (PROFILE_SAMPLES - 1) do {
    _heights pushBack (getTerrainHeightASL (_a vectorAdd (_step vectorMultiply _i)));
};

[_heights, (_heights select 0) + VS_EYE, (_heights select -1) + VS_TARGET]
