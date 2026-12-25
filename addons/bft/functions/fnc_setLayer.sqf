#include "script_component.hpp"
/*
 * Author: YonV
 * Turns a layer, or several together, on or off for one device class, kept in
 * the profile.
 *
 * Arguments:
 * 0: Device class, "" for what is open <STRING>
 * 1: Layer, or layers <STRING or ARRAY>
 * 2: On <BOOL>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["", "enemy", false] call tacbft_bft_fnc_setLayer
 *
 * Public: Yes
 */

params [["_class", "", [""]], ["_layer", "", ["", []]], ["_on", true, [false]]];

if (_class isEqualTo "") then {_class = [] call FUNC(viewClass)};
private _layers = ([[_layer], _layer] select (_layer isEqualType [])) select {_x in LAYERS || {_x in GVAR(channelLayers)}};
if (_layers isEqualTo []) exitWith {};
private _toggles = GVAR(layers) getOrDefault [_class, createHashMap];
{_toggles set [_x, _on]} forEach _layers;
GVAR(layers) set [_class, _toggles];
profileNamespace setVariable [PROFILE_LAYERS, GVAR(layers)];
saveProfileNamespace;
[CBA_missionTime] call FUNC(drawPrepare);
[QGVAR(layersChanged), [_class, _layer, _on]] call CBA_fnc_localEvent;
