#include "script_component.hpp"
/*
 * Author: YonV
 * Where a radial menu's target is, as a line end (steps 7 and 8): a track's
 * unit, live, when it has one; a drawing's first point; else the point pressed.
 *
 * Arguments:
 * 0: Context <HASHMAP>
 *
 * Return Value:
 * End: a unit <OBJECT> or a point [x, y] <ARRAY>
 *
 * Example:
 * [_context] call tacbft_draw_fnc_radialEnd
 *
 * Public: No
 */

params [["_context", createHashMap, [createHashMap]]];

private _pos = _context getOrDefault ["pos", [0, 0]];
private _target = _context getOrDefault ["target", []];
switch (_context getOrDefault ["kind", ""]) do {
    case RADIAL_KIND_DRAW: {((_target getOrDefault ["points", [_pos]]) # 0) select [0, 2]};
    case RADIAL_KIND_TRACK: {
        private _unit = _target param [2, objNull];
        if (_unit isEqualType objNull && {!isNull _unit}) exitWith {_unit};
        (_target param [3, _pos]) select [0, 2]
    };
    default {_pos}
}
