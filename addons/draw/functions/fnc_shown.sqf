#include "script_component.hpp"
/*
 * Author: YonV
 * Whether an item shows on the device that is open: its channel's layer is on
 * (MY MAP's too, the ME row: user, 2026-12-20), and the layer it belongs to -
 * its control's (CfgTacbftMeasures layer), or its marker's
 * (tacbft_bft_fnc_markerLayer: IP, AP and the other air points AIRSPACE).
 *
 * Arguments:
 * 0: Item <HASHMAP>
 * 1: Device class <STRING>
 *
 * Return Value:
 * Shown <BOOL>
 *
 * Example:
 * [_item, "full"] call tacbft_draw_fnc_shown
 *
 * Public: No
 */

params [["_item", createHashMap, [createHashMap]], ["_class", "", [""]]];

private _channel = _item getOrDefault ["channel", ""];
if (([_class, format [CHANNEL_LAYER, _channel]] call EFUNC(bft,layerShow)) isEqualTo LAYER_HIDDEN) exitWith {false};
private _control = _item getOrDefault ["tag", ""];
private _layer = "";
if (_control isNotEqualTo "") then {_layer = ([_control] call EFUNC(bft,measureType)) getOrDefault ["layer", ""]};
if (_layer isEqualTo "" && {(_item getOrDefault ["kind", ""]) isEqualTo KIND_MARKER}) then {
    _layer = [_item getOrDefault ["icon", ""]] call EFUNC(bft,markerLayer);
};
_layer isEqualTo "" || {([_class, _layer] call EFUNC(bft,layerShow)) isNotEqualTo LAYER_HIDDEN}
