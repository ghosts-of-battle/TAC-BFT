#include "script_component.hpp"
/*
 * Author: YonV
 * The texture of a track's frame: the vanilla NATO map marker for its
 * affiliation and type (CfgMarkers b_ / o_ / n_ plus type - MIL-STD-2525 /
 * APP-6 frame shapes). A type the affiliation has no marker for falls back to
 * that affiliation's unknown, then to the neutral unknown. Cached.
 *
 * Arguments:
 * 0: Affiliation letter: b, o, n or u <STRING>
 * 1: Type, for example "inf" or "armor" <STRING>
 *
 * Return Value:
 * Texture path <STRING>
 *
 * Example:
 * ["o", "armor"] call tacbft_bft_fnc_trackIcon
 *
 * Public: No
 */

params [["_affil", AFFIL_FRIENDLY, [""]], ["_type", TYPE_FALLBACK, [""]]];

private _key = format ["%1_%2", _affil, _type];
private _cached = GVAR(iconCache) getOrDefault [_key, ""];
if (_cached isNotEqualTo "") exitWith {_cached};

private _cfg = configFile >> "CfgMarkers";
private _class = [_key, format ["%1_%2", _affil, TYPE_FALLBACK], format ["%1_%2", AFFIL_NEUTRAL, TYPE_FALLBACK]] select {isClass (_cfg >> _x)};
private _icon = getText (_cfg >> (_class param [0, ""]) >> "icon");
GVAR(iconCache) set [_key, _icon];
_icon
