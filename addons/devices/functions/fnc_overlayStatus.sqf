#include "script_component.hpp"
/*
 * Author: YonV
 * The status row's cells, left to right: each icon of GVAR(overlayOrder)
 * asked of its provider (GVAR(overlayProviders), FUNC(overlayProviders)). An
 * icon with no provider, or a provider that answers nothing usable, is a dim
 * "--" rather than a gap, so the row keeps its shape.
 *
 * Each cell also carries its icon's texture (GVAR(overlayIcons), keyed like
 * the providers; user, 2026-12-04: docs/DESIGN_PHONE_WALKING.md draws an icon
 * and the value) - "" where the key has none, and FUNC(overlayDraw) then
 * keeps the word.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Cells, [[icon word, value, state, icon texture or ""], ...] <ARRAY>
 *
 * Example:
 * private _cells = [] call tacbft_devices_fnc_overlayStatus
 *
 * Public: No
 */

private _providers = missionNamespace getVariable [QGVAR(overlayProviders), createHashMap];
private _icons = missionNamespace getVariable [QGVAR(overlayIcons), createHashMap];
((missionNamespace getVariable [QGVAR(overlayOrder), []]) select [0, OVERLAY_STATUS_CELLS]) apply {
    private _icon = _x;
    private _cell = [] call (_providers getOrDefault [_icon, {}]);
    if (isNil "_cell" || {!(_cell isEqualType [])} || {count _cell < 3}) then {_cell = [_icon, "--", STATE_OFF]};
    // A provider may name its own picture for this tick (BATT: by charge).
    private _texture = _cell param [3, _icons getOrDefault [_icon, ""]];
    if !(_texture isEqualType "") then {_texture = ""};
    [_cell select 0, _cell select 1, _cell select 2, _texture]
}
