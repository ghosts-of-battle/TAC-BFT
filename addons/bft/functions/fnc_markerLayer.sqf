#include "script_component.hpp"
/*
 * Author: YonV
 * The layer a map marker's icon belongs to, "" for none: AIRSPACE for the air
 * control points (IP, AP, BP, CP, EP, ORBIT, DZ, the LZs), AIR and SEA for the
 * air and naval unit symbols, SEA for the dive and landing points. A marker
 * class may name its own: "tacbft_layer" in CfgMarkers.
 *
 * Arguments:
 * 0: CfgMarkers class <STRING>
 *
 * Return Value:
 * Layer <STRING>
 *
 * Example:
 * ["iconcasip"] call tacbft_bft_fnc_markerLayer
 *
 * Public: Yes
 */

params [["_class", "", [""]]];

if (_class isEqualTo "") exitWith {""};
private _key = toLowerANSI _class;
if (_key in GVAR(markerLayers)) exitWith {GVAR(markerLayers) get _key};
private _layer = toLowerANSI getText (configFile >> "CfgMarkers" >> _class >> MARKER_LAYER_PROPERTY);
if !(_layer in LAYERS) then {
    _layer = "";
    {
        _x params ["_of", "_parts"];
        if ((_parts findIf {_x in _key}) > -1) exitWith {_layer = _of};
    } forEach MARKER_LAYER_PARTS;
};
GVAR(markerLayers) set [_key, _layer];
_layer
