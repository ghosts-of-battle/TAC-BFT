#include "script_component.hpp"
/*
 * Author: YonV
 * Makes a draw bar channel a layer of the BFT: FUNC(layerShow) answers for it,
 * on by default, and the LAYERS pane lists it under MARKS BY, in the order
 * channels are registered. The name is text, or code given the layer id that
 * answers the name or [name, note] each time the pane is drawn.
 *
 * Arguments:
 * 0: Layer id, "ch:<channel id>" <STRING>
 * 1: Name shown in the LAYERS pane <STRING, CODE>
 *
 * Return Value:
 * Registered <BOOL>
 *
 * Example:
 * ["ch:fires", "FIRES"] call tacbft_bft_fnc_registerChannelLayer
 *
 * Public: Yes
 */

params [["_layer", "", [""]], ["_name", "", ["", {}]]];

if (_layer isEqualTo "" || {_layer in LAYERS}) exitWith {false};
GVAR(channelLayers) set [_layer, _name];
GVAR(channelLayerOrder) pushBackUnique _layer;
true
