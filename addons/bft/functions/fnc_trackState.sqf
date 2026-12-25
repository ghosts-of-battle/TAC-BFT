#include "script_component.hpp"
/*
 * Author: YonV
 * A track's state from the age of its last report
 * (docs/DESIGN_BFT_FUNCTIONS.md section 3): live, stale after staleAfter
 * seconds, dropped after dropAfter minutes (0: never). A track a person
 * reported does not go stale - it shows its age and stays until cleared.
 *
 * Arguments:
 * 0: Track record <ARRAY>
 * 1: Mission time now (optional) <NUMBER>
 *
 * Return Value:
 * "live", "stale" or "dropped" <STRING>
 *
 * Example:
 * [_record] call tacbft_bft_fnc_trackState
 *
 * Public: No
 */

params [["_record", [], [[]]], ["_now", CBA_missionTime, [0]]];

private _source = _record select TRACK_SOURCE;
if (_source in [SOURCE_PERSON, SOURCE_TERRAIN]) exitWith {STATE_LIVE};

private _age = _now - (_record select TRACK_LAST);
if (GVAR(dropAfter) > 0 && {_age > GVAR(dropAfter) * SECONDS_PER_MINUTE}) exitWith {STATE_DROPPED};
[STATE_LIVE, STATE_STALE] select (_age > GVAR(staleAfter))
