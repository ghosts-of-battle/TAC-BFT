#include "script_component.hpp"
/*
 * Author: YonV
 * A mark's colours, each [id, word, classes tried in order].
 *
 * Arguments:
 * 0: The kind: "smoke", "flare" or "strobe" <STRING>
 *
 * Return Value:
 * The colours <ARRAY>
 *
 * Example:
 * ["flare"] call tacbft_app_adminpanel_fnc_markColours
 *
 * Public: No
 */

params [["_kind", "smoke", [""]]];

switch (_kind) do {
    case "flare": {MARK_FLARE};
    case "strobe": {MARK_STROBE};
    default {MARK_SMOKE};
}
