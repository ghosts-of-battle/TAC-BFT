#include "script_component.hpp"
/*
 * Author: YonV
 * Metres one screen pixel covers on a map control at its current zoom, so a
 * width or an offset given in pixels can be drawn in the world.
 *
 * Arguments:
 * 0: Map control <CONTROL>
 *
 * Return Value:
 * Metres per pixel <NUMBER>
 *
 * Example:
 * [_map] call tacbft_draw_fnc_mapScale
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]]];

(_map ctrlMapScreenToWorld [0.5, 0.5]) distance2D (_map ctrlMapScreenToWorld [0.5 + pixelW, 0.5])
