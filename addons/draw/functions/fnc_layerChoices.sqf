#include "script_component.hpp"
/*
 * Author: YonV
 * The layers DRAW ON LAYER and DROP MARK offer: MY MAP and the layers the
 * player is on (FUNC(canPlace)), in the LAYERS pane's order and with its names
 * (FUNC(channelName)). One whose layer is off is listed but not usable.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * [[channel id, name, note, usable], ...] <ARRAY>
 *
 * Example:
 * [] call tacbft_draw_fnc_layerChoices
 *
 * Public: No
 */

private _unit = call CBA_fnc_currentUnit;
private _rows = [];
{
    _x params ["_id"];
    if !([_unit, _id] call FUNC(canPlace)) then {continue};
    ([_id] call FUNC(channelName)) params ["_name", "_note"];
    private _on = (["", format [CHANNEL_LAYER, _id]] call EFUNC(bft,layerShow)) isNotEqualTo LAYER_HIDDEN;
    if (!_on) then {_note = LAYER_PICK_OFF};
    _rows pushBack [_id, _name, _note, _on];
} forEach ([] call FUNC(channels));
_rows
