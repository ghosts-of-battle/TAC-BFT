#include "script_component.hpp"
/*
 * Author: YonV
 * The radial menu's target provider for TROOPS IN CONTACT marks
 * (tacbft_tacpad_fnc_registerRadial): the TIC mark under the press
 * (FUNC(srvTic), FUNC(cltMarker)), so it can be deleted (user, 2026-12-24:
 * "I need a way to delete tick markers ... I can't seem to do anything with
 * them").
 *
 * Arguments:
 * 0: The map <CONTROL>
 * 1: The press, in screen coordinates <ARRAY>
 *
 * Return Value:
 * Target <HASHMAP>: kind TIC_RADIAL_KIND, target (the marker's name), title,
 * lines, at; empty for none
 *
 * Example:
 * [_map, [_mx, _my]] call tacbft_messaging_fnc_ticRadialTarget
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]], ["_screen", [0, 0], [[]]]];

private _best = "";
private _bestD = TIC_HIT_R;
{
    if (_x find TIC_PREFIX isNotEqualTo 0) then {continue};
    private _d = (_map ctrlMapWorldToScreen getMarkerPos _x) distance2D _screen;
    if (_d < _bestD) then {
        _best = _x;
        _bestD = _d;
    };
} forEach allMapMarkers;
if (_best isEqualTo "") exitWith {createHashMap};

createHashMapFromArray [
    ["kind", TIC_RADIAL_KIND],
    ["target", _best],
    ["title", markerText _best],
    ["lines", []],
    ["at", (getMarkerPos _best) select [0, 2]]
]
