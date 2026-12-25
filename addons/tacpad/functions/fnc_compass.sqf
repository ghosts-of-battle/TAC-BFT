#include "script_component.hpp"
/*
 * Author: YonV
 * The compass on the device maps (user, 2026-12-24: "just a simple arrow, no
 * big box"; "The arrow is supposed to be a compass that always points north
 * depending on where I turn"; "put the degrees on the top menu bar of all
 * devices"): one needle, no box, no letters, no degrees. FUNC(compassTick)
 * turns it to north from where you face and colours it for day or night,
 * every frame until the needle is gone - one loop per needle, on every host.
 *
 * Arguments:
 * 0: Parent <CONTROL>
 * 1: Its top left in the parent [x, y] <ARRAY>
 * 2: Line height, -1 for the one text size <NUMBER> (optional, default -1)
 *
 * Return Value:
 * [width, height] in UI units <ARRAY>
 *
 * Example:
 * [_body, [0, 0]] call tacbft_tacpad_fnc_compass
 *
 * Public: No
 */

params [
    ["_parent", controlNull, [controlNull]],
    ["_at", [0, 0], [[]], 2],
    ["_lineH", -1, [0]]
];

if (isNull _parent) exitWith {[0, 0]};
_at params ["_left", "_top"];
([_lineH] call FUNC(compassSize)) params ["_w", "_h"];
private _needle = [_parent, [_left, _top, _h], COMPASS_ARROW, COMPASS_DAY_RGBA] call FUNC(drawIcon);
[_needle] call FUNC(compassTick);
[{
    params ["_needle", "_handle"];
    if (isNull _needle) exitWith {[_handle] call CBA_fnc_removePerFrameHandler};
    [_needle] call FUNC(compassTick);
}, 0, _needle] call CBA_fnc_addPerFrameHandler;
[_w, _h]
