#include "script_component.hpp"
/*
 * Author: YonV
 * The rows C2 gives one bft layer (tacbft_bft_fnc_registerLayer): the player's
 * side's measures whose type is on that layer, and - on the measures layer -
 * the plain drawings meant for him (his squad's, his platoon's, the side's).
 * Everyone on the side sees every measure; ownership is for the HUD and the
 * triggers. A shaped row:
 *
 *     [shape, points, size, colour, label, type, dash, fillAlpha, alt]
 *
 * A measure leaves colour [], dash -1 and fillAlpha -1 to its type's
 * (CfgTacbftMeasures); a plain drawing carries its own, type "".
 *
 * Arguments:
 * 0: Layer <STRING>
 *
 * Return Value:
 * Rows <ARRAY>
 *
 * Example:
 * ["airspace"] call tacbft_c2_fnc_layerRows
 *
 * Public: No
 */

params [["_layer", "", [""]]];

private _side = side group player;
private _squad = groupId group player;
private _rows = [];
{
    if ((_x get "side") isNotEqualTo _side) then {continue};
    private _type = _x get "type";
    if (_type isEqualTo "") then {
        if (_layer isNotEqualTo LAYER_MEASURES || {!([_x, _squad] call FUNC(owns))}) then {continue};
        _rows pushBack [_x get "shape", _x get "points", _x get "size", _x getOrDefault ["colour", COLOUR_INK], _x get "name", "", _x getOrDefault ["dash", 0], 0, []];
        continue;
    };
    if ((([_type] call EFUNC(bft,measureType)) getOrDefault ["layer", LAYER_MEASURES]) isNotEqualTo _layer) then {continue};
    // A marker's own icon goes last, after the geometry slot (tacbft_bft SROW_ICON).
    _rows pushBack [_x get "shape", _x get "points", _x get "size", [], [_x] call FUNC(measureLabel), _type, -1, -1, _x get "alt", [], _x getOrDefault ["icon", ""]];
} forEach ([] call FUNC(measureList));
_rows
