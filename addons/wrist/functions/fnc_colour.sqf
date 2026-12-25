#include "script_component.hpp"
/*
 * Author: YonV
 * A colour for the watch screen (docs/DESIGN_WATCH.md section 3b). The screen
 * has no colour of its own:
 *
 * - "ground", "ink", "accent", "line": the tablet theme
 *   (tacbft_tacpad_fnc_theme); TAC-BFT Night's values without it (section 10)
 * - "waypoint", "hostile": the BFT colour settings (Friendly and Hostile),
 *   their defaults without BFT
 * - "link": the BFT link dot's green
 *
 * Arguments:
 * 0: Token <STRING>
 *
 * Return Value:
 * RGBA <ARRAY>
 *
 * Example:
 * private _ink = ["ink"] call tacbft_wrist_fnc_colour
 *
 * Public: No
 */

params [["_token", "ink", [""]]];

switch (_token) do {
    case "waypoint": {((missionNamespace getVariable [QEGVAR(bft,colourFriendly), WAYPOINT_FALLBACK]) select [0, 3]) + [1]};
    case "hostile": {((missionNamespace getVariable [QEGVAR(bft,colourHostile), HOSTILE_FALLBACK]) select [0, 3]) + [1]};
    case "link": {LINK_GREEN};
    default {
        if (isNil QEFUNC(tacpad,theme)) exitWith {
            NIGHT_THEME select ((["ground", "ink", "accent", "line"] find _token) max 0)
        };
        [_token] call OPTFUNC(tacpad,theme)
    };
}
