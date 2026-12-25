#include "script_component.hpp"
/*
 * Author: YonV
 * What a press on the map landed on, for the radial menu: the target
 * providers are asked in order and the first answer wins; with none, it is a
 * point on the map, titled with its grid (FUNC(registerRadial)).
 *
 * Arguments:
 * 0: The map <CONTROL>
 * 1: The press, in screen coordinates [x, y] <ARRAY>
 *
 * Return Value:
 * Context <HASHMAP>: map, screen, pos, kind, target, title, lines, and what
 * the target provider adds (at, details)
 *
 * Example:
 * [_map, [_mx, _my]] call tacbft_tacpad_fnc_radialContext
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]], ["_screen", [0, 0], [[]], 2]];

private _world = _map ctrlMapScreenToWorld _screen;
private _pos = [_world # 0, _world # 1];
private _context = createHashMapFromArray [
    ["map", _map],
    ["screen", _screen],
    ["pos", _pos],
    ["kind", RADIAL_KIND_POINT],
    ["target", _pos],
    ["title", format ["GRID %1", mapGridPosition _pos]],
    ["lines", []]
];

private _providers = (values GVAR(radialTargetProviders)) select {(_x # 1) isEqualType {}};
_providers sort true;
{
    private _answer = [_map, _screen, _pos] call (_x # 1);
    if (!isNil "_answer" && {_answer isEqualType createHashMap} && {count _answer > 0}) exitWith {
        _context merge [_answer, true];
    };
} forEach _providers;

_context
