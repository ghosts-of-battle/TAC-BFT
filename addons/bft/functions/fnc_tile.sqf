#include "script_component.hpp"
/*
 * Author: YonV
 * The BFT tile (DESIGN_BFT_UI.md section 5), a provider for
 * tacbft_tacpad_apps' band: live / stale on the map, for example "12 / 3",
 * the link state as the tile's state, and a tap opens SETTINGS > BFT.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Tile entries: one [appId, kicker, qualifier, value, detail, state] <ARRAY>
 *
 * Example:
 * [] call tacbft_bft_fnc_tile
 *
 * Public: No
 */

if (!GVAR(on)) exitWith {[]};
([] call FUNC(getCounts)) params ["_live", "_stale"];
private _link = GVAR(link);
[[
    APP_ID,
    "BFT",
    toUpper _link,
    format ["%1 / %2", _live, _stale],
    "LIVE / STALE",
    (TILE_STATES) getOrDefault [_link, "rest"]
]]
