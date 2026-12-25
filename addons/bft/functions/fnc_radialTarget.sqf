#include "script_component.hpp"
/*
 * Author: YonV
 * The radial menu's target provider for tracks (tacbft_tacpad_fnc_registerRadial,
 * docs/new/PLAN_ATAK_STYLE.md step 2): the track under the press, as a tap on
 * it finds it (FUNC(hitTest)), with its details as the info box's lines.
 *
 * Arguments:
 * 0: The map <CONTROL>
 * 1: The press, in screen coordinates <ARRAY>
 *
 * Return Value:
 * Target <HASHMAP>: kind "track", target (the hit), title, lines, at (the
 * track's object, else its place, for the tapped-point box), details (every
 * line); empty for none
 *
 * Example:
 * [_map, [_mx, _my]] call tacbft_bft_fnc_radialTarget
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]], ["_screen", [0, 0], [[]]]];

if (!GVAR(on)) exitWith {createHashMap};
private _hit = [_map, _screen] call FUNC(hitTest);
if (_hit isEqualTo []) exitWith {createHashMap};

_hit params ["_id", "_kind", ["_object", objNull], ["_at", []]];
private _title = toUpper (([_id] call FUNC(trackById)) param [TRACK_CALLSIGN, ""]);
if (_title isEqualTo "") then {_title = toUpper _kind};

private _details = [_hit] call FUNC(details);
createHashMapFromArray [
    ["kind", RADIAL_KIND_TRACK],
    ["target", _hit],
    ["title", _title],
    ["lines", _details select [0, RADIAL_DETAIL_LINES]],
    ["at", [_at, _object] select (_object isEqualType objNull && {!isNull _object})],
    // Every line, for a details drawer (MAP FIRST, step 9).
    ["details", _details]
]
