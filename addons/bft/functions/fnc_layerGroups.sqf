#include "script_component.hpp"
/*
 * Author: YonV
 * The rows the LAYERS pane lists, by
 * heading (LAYER_GROUPS), then the drawings' channels under MARKS BY in the
 * order they were registered (user, 2026-12-20: layout B). The squad row is
 * named after the player's group; a channel's name and note come from its
 * registration (FUNC(registerChannelLayer)). A row nothing feeds (LAYERS_FED)
 * is left out.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Groups [[heading, [[layers the row turns on and off, name, note], ...]], ...] <ARRAY>
 *
 * Example:
 * [] call tacbft_bft_fnc_layerGroups
 *
 * Public: Yes
 */

private _group = group (call CBA_fnc_currentUnit);
private _squad = groupId _group;
if (isNull _group || _squad isEqualTo "") then {_squad = LAYER_SQUAD_NAME};
private _groups = (LAYER_GROUPS) apply {
    _x params ["_title", "_rows"];
    [_title, (_rows select {
        ((_x # 0) findIf {!(_x in LAYERS_FED) || {_x in GVAR(layerProviders)}}) >= 0
    }) apply {
        _x params ["_layers", "_name", "_note"];
        [_layers, [_name, toUpper _squad] select (LAYER_SQUAD in _layers), _note]
    }]
};
private _channels = [];
{
    private _named = GVAR(channelLayers) getOrDefault [_x, ""];
    if (_named isEqualType {}) then {_named = [_x] call _named};
    if (_named isEqualType "") then {_named = [_named, ""]};
    _named params [["_name", "", [""]], ["_note", "", [""]]];
    _channels pushBack [_x, _name, _note];
} forEach (GVAR(channelLayerOrder) select {_x in GVAR(channelLayers)});
if (_channels isNotEqualTo []) then {_groups pushBack [LAYER_GROUP_CHANNELS, _channels]};
_groups
