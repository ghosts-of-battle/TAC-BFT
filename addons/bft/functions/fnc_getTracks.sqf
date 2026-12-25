#include "script_component.hpp"
/*
 * Author: YonV
 * The only way the map layer and the BFT tile read tracks
 * (docs/DESIGN_BFT_FUNCTIONS.md section 7): the sampled tracks this player
 * holds, the reported tracks the server shares, runways and
 * helipads, minus dropped ones. The view filter is FUNC(drawPrepare)'s; this
 * returns every row.
 *
 * Arguments:
 * 0: View (optional, unused: kept for callers) <STRING>
 * 1: Kinds to keep, empty for all (optional) <ARRAY>
 *
 * Return Value:
 * [[record, state], ...] <ARRAY>
 *
 * Example:
 * private _hostiles = ["", ["hostile"]] call tacbft_bft_fnc_getTracks
 *
 * Public: Yes
 */

params [["_view", "", [""]], ["_kinds", [], [[]]]];

private _now = CBA_missionTime;
private _out = [];
private _all = (values GVAR(tracks)) + (missionNamespace getVariable [QGVAR(reported), []])
    + GVAR(runways) + GVAR(helipads);
{
    if (_kinds isNotEqualTo [] && {!((_x select TRACK_KIND) in _kinds)}) then {continue};
    private _state = [_x, _now] call FUNC(trackState);
    if (_state isEqualTo STATE_DROPPED) then {continue};
    _out pushBack [_x, _state];
} forEach _all;
_out
