#include "script_component.hpp"
/*
 * Author: YonV
 * Turns a map layer on or off on the flight panels' map, the map panel's left
 * key on two flight panels (user, 2026-12-24: "F7 customizable but default
 * height layer on"; tacbft_devices_mapKey3, FUNC(sideKey)). The layers are
 * BFT's (tacbft_bft_fnc_setLayer), kept in the profile for the panels' class.
 *
 * Arguments:
 * 0: Choice id from MAP_KEY_LAYERS, "" for none <STRING>
 *
 * Return Value:
 * Turned <BOOL>
 *
 * Example:
 * ["height"] call tacbft_devices_fnc_mapLayerToggle
 *
 * Public: No
 */

params [["_choice", "", [""]]];

if (_choice isEqualTo "" || {isNil QEFUNC(bft,setLayer)}) exitWith {false};
private _at = MAP_KEY_LAYERS findIf {(_x # 0) isEqualTo _choice};
if (_at < 0) exitWith {false};
private _layers = (MAP_KEY_LAYERS # _at) # 1;
private _on = ([DEVICE_CLASS_PORTRAIT, _layers] call EFUNC(bft,layerShow)) isNotEqualTo MAP_LAYER_SHOW_NO;
[DEVICE_CLASS_PORTRAIT, _layers, !_on] call EFUNC(bft,setLayer);
true
