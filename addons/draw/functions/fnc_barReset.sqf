#include "script_component.hpp"
/*
 * Author: YonV
 * Puts the bar back to MARKER with nothing drawn (after PLACE or CANCEL;
 * DESIGN_BFT_UI.md section 14, "The bar opens on MARKER and goes back to
 * MARKER after each PLACE or CANCEL"). The picks that are the man's habit -
 * tab, colour, size, width, channel - stay.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * State <HASHMAP>
 *
 * Example:
 * [] call tacbft_draw_fnc_barReset
 *
 * Public: No
 */

private _old = uiNamespace getVariable [QGVAR(state), createHashMap];
// The layer drawn on stays; the first time, the one the profile kept (FUNC(quickState)).
private _saved = profileNamespace getVariable [QUICK_PROFILE, QUICK_DEFAULT];
private _channel = _old getOrDefault ["channel", [CHANNEL_DEFAULT, _saved # 1] select (_saved isEqualTypeArray [0, ""])];
if !([player, _channel] call FUNC(canPlace)) then {
    _channel = [CHANNEL_MINE, CHANNEL_DEFAULT] select ([player, CHANNEL_DEFAULT] call FUNC(canPlace));
};
private _colour = _old getOrDefault ["colour", COLOUR_DEFAULT];
private _state = createHashMapFromArray [
    ["map", _old getOrDefault ["map", controlNull]],
    ["tool", TOOL_MARKER],
    ["points", []],
    ["done", false],
    ["drag", false],
    ["tab", _old getOrDefault ["tab", ""]],
    ["unit", _old getOrDefault ["unit", UNIT_DEFAULT]],
    ["side", _old getOrDefault ["side", COLOUR_DEFAULT]],
    ["icon", _old getOrDefault ["icon", [UNIT_DEFAULT, COLOUR_DEFAULT] call FUNC(unitIcon)]],
    ["axis", ""],
    ["task", ""],
    ["colour", _colour],
    ["size", _old getOrDefault ["size", SIZE_DEFAULT]],
    ["width", _old getOrDefault ["width", SIZE_DEFAULT]],
    ["dir", 0],
    ["text", ""],
    ["channel", _channel],
    ["tag", ""],
    ["fill", false],
    ["fillPct", 0],
    ["dashed", false],
    ["locked", false],
    ["alt", []],
    ["edit", ""],
    ["echelon", 0],
    ["strength", 0],
    ["designation", ""],
    ["higher", ""],
    ["additional", ""],
    ["condition", 0],
    ["hq", false],
    ["planned", false],
    ["dirArrow", false],
    ["mod1", ""],
    ["mod2", ""],
    ["dtg", ""],
    ["cursor", []]
];
uiNamespace setVariable [QGVAR(state), _state];
_state
