#include "script_component.hpp"
/*
 * Author: YonV
 * How a layer shows on a device class: SHOW_NO when it is off there, else how
 * it is drawn (LAYER_SHOW) - rolled up when SETTINGS > BFT's GROUP filter says
 * so. Off by default: LAYERS_OFF everywhere, LAYERS_OFF_SMALL on the phone and
 * the side device.
 * Everything else, channel layers with it, is on. Of several layers, the first
 * that shows.
 *
 * Arguments:
 * 0: Device class, "" for what is open <STRING>
 * 1: Layer, or layers <STRING or ARRAY>
 *
 * Return Value:
 * One of the SHOW_* values <STRING>
 *
 * Example:
 * ["", "enemy"] call tacbft_bft_fnc_layerShow
 *
 * Public: Yes
 */

params [["_class", "", [""]], ["_layer", "", ["", []]]];

if (_class isEqualTo "") then {_class = [] call FUNC(viewClass)};
if (_layer isEqualType []) exitWith {
    private _shows = (_layer apply {[_class, _x] call FUNC(layerShow)}) - [SHOW_NO];
    _shows param [0, SHOW_NO]
};
if !(_layer in LAYERS || {_layer in GVAR(channelLayers)}) exitWith {SHOW_NO};
private _default = !(_layer in LAYERS_OFF) && {!(_class in CLASSES_SMALL && {_layer in LAYERS_OFF_SMALL})};
if !((GVAR(layers) getOrDefault [_class, createHashMap]) getOrDefault [_layer, _default]) exitWith {SHOW_NO};
if (_layer in LAYERS_ROLLED && {([FILTER_GROUPS] call FUNC(filter)) isEqualTo GROUPS_ROLLED}) exitWith {SHOW_ROLLED};
(LAYER_SHOW) getOrDefault [_layer, SHOW_YES]
