#include "script_component.hpp"
/*
 * Author: YonV
 * The marker class of a unit type on a side: the side's prefix is its shape -
 * a rectangle for a friend, a diamond for a hostile, a square for a neutral
 * (SIDES). A type the game does not have for the side takes the neutral
 * one, then the side's "unknown", then a dot.
 *
 * Arguments:
 * 0: Unit type, from UNIT_TYPES <STRING>
 * 1: Side's colour id, from SIDES <STRING>
 *
 * Return Value:
 * CfgMarkers class <STRING>
 *
 * Example:
 * ["armor", "opfor"] call tacbft_draw_fnc_unitIcon
 *
 * Public: No
 */

params [["_type", UNIT_DEFAULT, [""]], ["_side", COLOUR_DEFAULT, [""]]];

private _prefix = (SIDES param [SIDES findIf {(_x # 0) isEqualTo _side}, SIDES # 1]) # 2;
private _classes = [_prefix + _type, SIDE_PREFIX_SPARE + _type, _prefix + UNIT_TYPE_FALLBACK];
private _at = _classes findIf {isClass (configFile >> "CfgMarkers" >> _x)};
[ICON_FALLBACK, _classes param [_at, ""]] select (_at >= 0)
