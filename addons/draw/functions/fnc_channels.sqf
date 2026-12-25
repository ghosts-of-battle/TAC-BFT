#include "script_component.hpp"
/*
 * Author: YonV
 * The map layers (DESIGN_BFT_UI.md section 14, "Custom channels, not the
 * game's"): MY MAP first, then a set-up a storage addon put in tacbft_db_web
 * (tacbft_db, 2026-12-15), else the built-in layers (CHANNELS_DEFAULT) by the
 * names in the server's CBA settings (draw layerSquad...;
 * CHANNEL_SETTINGS). An empty name drops that layer. Kept: the names
 * do not change in game; a set-up that arrives later empties the cache
 * (tacbft_db_fnc_webApply).
 *
 * The settings give only names (user, 2026-12-20: "kiss"): who is on a layer
 * is the built-in one's. Which way a mark goes is FUNC(canRead)'s.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Layers [[id, name, who is on it (rules)], ...] <ARRAY>
 *
 * Example:
 * [] call tacbft_draw_fnc_channels
 *
 * Public: Yes
 */

if (!isNil QGVAR(channelCache)) exitWith {GVAR(channelCache)};

private _rows = +((createHashMapFromArray (missionNamespace getVariable [QEGVAR(db,web), []])) getOrDefault ["draw", []]);
if (_rows isEqualTo []) then {
    private _settings = createHashMapFromArray CHANNEL_SETTINGS;
    {
        _x params ["_id", "", "_who"];
        private _name = trim (missionNamespace getVariable [_settings getOrDefault [_id, ""], ""]);
        if (_name isNotEqualTo "") then {_rows pushBack [_id, toUpper _name, _who]};
    } forEach CHANNELS_DEFAULT;
};

private _layers = [[CHANNEL_MINE, CHANNEL_MINE_NAME, []]] + (_rows apply {_x params ["_id", "_name", ["_who", []]]; [_id, _name, _who]});
GVAR(channelCache) = _layers;
_layers
