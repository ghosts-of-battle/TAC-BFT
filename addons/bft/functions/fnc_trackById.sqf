#include "script_component.hpp"
/*
 * Author: YonV
 * A track record by id: the sampled table, then the reported
 * list, runways and helipads.
 *
 * Arguments:
 * 0: Track id <STRING>
 *
 * Return Value:
 * Record, [] when there is none <ARRAY>
 *
 * Example:
 * ["r3_1"] call tacbft_bft_fnc_trackById
 *
 * Public: No
 */

params [["_id", "", [""]]];

if (_id isEqualTo "") exitWith {[]};
private _rec = GVAR(tracks) getOrDefault [_id, []];
if (_rec isNotEqualTo []) exitWith {_rec};
private _rows = (missionNamespace getVariable [QGVAR(reported), []]) + GVAR(runways) + GVAR(helipads);
_rows param [_rows findIf {(_x select TRACK_ID) isEqualTo _id}, []]
