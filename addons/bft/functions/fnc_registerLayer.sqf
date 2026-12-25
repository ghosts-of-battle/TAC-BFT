#include "script_component.hpp"
/*
 * Author: YonV
 * Lets another addon supply rows for a layer. The
 * provider is called on each track tick with [device class] and returns rows of
 * either form, mixed freely:
 *
 * - point: [position, CfgMarkers class, label, colour RGBA, type, ring radius m]
 * - shaped (DESIGN_C2_APP.md "BFT changes"): [shape, points, size, colour RGBA,
 *   label, type, dash 0/1, fillAlpha], optionally then the altitude band
 *   [floor, ceiling] m for the label. Shape is one of line, free, arrow,
 *   corridor, rectangle, circle, ellipse, area, point, label; points and size
 *   as FUNC(shapeOutline). A colour of [] or a dash or fillAlpha of -1 takes
 *   the type's (FUNC(measureType)). Drawn by FUNC(shapeDraw).
 *
 * The type is a measure type id (CfgTacbftMeasures). A layer draws nothing
 * until something registers for it.
 *
 * Arguments:
 * 0: Layer, one of LAYERS <STRING>
 * 1: Provider <CODE>
 *
 * Return Value:
 * Registered <BOOL>
 *
 * Example:
 * ["threat", {[[_pos, "o_antiair", "SA-8", [1, 0, 0, 1], "aa", 3000]]}] call tacbft_bft_fnc_registerLayer
 * ["airspace", {[["circle", [[1000, 2000]], 400, [], "ROZ HAWK", "roz", -1, -1, [0, 300]]]}] call tacbft_bft_fnc_registerLayer
 *
 * Public: Yes
 */

params [["_layer", "", [""]], ["_provider", {}, [{}]]];

if !(_layer in LAYERS) exitWith {
    WARNING_1("registerLayer: '%1' is not a layer",_layer);
    false
};
private _list = GVAR(layerProviders) getOrDefault [_layer, []];
_list pushBack _provider;
GVAR(layerProviders) set [_layer, _list];
true
