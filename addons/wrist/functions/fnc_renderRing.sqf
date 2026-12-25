#include "script_component.hpp"
/*
 * Author: YonV
 * Draws the ring, on every screen (docs/DESIGN_WATCH.md section 3b, "The
 * ring"; DESIGN_WATCH_MOCKUPS.html section 1):
 *
 * - the band, in the theme's line colour; the whole band hostile red when jammed
 * - the 30-degree ticks and the N marker, turned with your heading
 * - the notch at the top, where you face
 * - a blue dot per waypoint at its bearing, white edged, the nearest largest
 *
 * Arguments:
 * 0: Heading <NUMBER>
 * 1: Waypoints [[relative bearing, distance], ...] <ARRAY>
 * 2: Jammed <BOOL>
 *
 * Return Value:
 * None
 *
 * Example:
 * [42, [[60, 3100]], false] call tacbft_wrist_fnc_renderRing
 *
 * Public: No
 */

params [
    ["_heading", 0, [0]],
    ["_waypoints", [], [[]]],
    ["_jammed", false, [false]]
];

private _ctrls = GVAR(ctrls);
private _ink = ["ink"] call FUNC(colour);
private _ground = ["ground"] call FUNC(colour);
private _hostile = ["hostile"] call FUNC(colour);

(_ctrls get "ring") ctrlSetTextColor ([["line"] call FUNC(colour), _hostile] select _jammed);
(_ctrls get "notch") ctrlSetTextColor _ink;

private _ticks = _ctrls get "ticks";
_ticks ctrlSetTextColor _ink;
_ticks ctrlSetAngle [-_heading, ROTATE_CENTRE, ROTATE_CENTRE];
_ticks ctrlCommit 0;

// North, where it is from where you face.
private _north = -_heading;
[_ctrls get "north", RING_R * sin _north, -RING_R * cos _north, N_DISC_R, _ink] call FUNC(disc);
[_ctrls get "northText", "N", [RING_R * sin _north, -RING_R * cos _north + N_TEXT_DROP, N_TEXT_SIZE, FONT_LABEL_BOLD, 1, ANCHOR_CENTRE], [_ground select 0, _ground select 1, _ground select 2, 1], false] call FUNC(text);

// Blue dots. The nearest is the largest.
{
    _x params ["_prefix", "_list", "_rgba"];
    private _nearest = -1;
    if (_list isNotEqualTo []) then {
        private _dists = _list apply {_x select 1};
        _nearest = _dists find (selectMin _dists);
    };
    for "_i" from 0 to (RING_DOTS_MAX - 1) do {
        private _entry = _list param [_i, []];
        private _shown = _entry isNotEqualTo [];
        private _bearing = _entry param [0, 0];
        private _r = RING_DOT_R * ([RING_DOT_FAR_SCALE, 1] select (_i isEqualTo _nearest));
        private _dx = RING_R * sin _bearing;
        private _dy = -RING_R * cos _bearing;
        [_ctrls get format ["%1Edge%2", _prefix, _i], _dx, _dy, _r + RING_DOT_EDGE / 2, DOT_EDGE_RGBA, _shown] call FUNC(disc);
        [_ctrls get format ["%1%2", _prefix, _i], _dx, _dy, _r - RING_DOT_EDGE / 2, _rgba, _shown] call FUNC(disc);
    };
} forEach [
    ["wp", _waypoints, ["waypoint"] call FUNC(colour)]
];
