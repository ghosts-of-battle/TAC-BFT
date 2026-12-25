#include "script_component.hpp"
/*
 * Author: YonV
 * Raises the watch: the RscTitles layer, its controls placed from the
 * position and size settings, the opening screen, and the 0.2 s refresh
 * (docs/DESIGN_WATCH.md section 8, wristShow). The pattern of the ACE3
 * altimeter's show; none of its code.
 *
 * Draw order (section 3a): a square in the theme ground behind the screen,
 * the round watch art on top (its hole makes the square a round screen),
 * then the screen content. The content is laid out in the mockup's units
 * (FUNC(place)) inside the screen circle of TAC_WRIST_WATCH_layout.json:
 * the ring, the Squad radar, the Nav arrow, the HALO arc, the Net rows, the
 * zones, the page dots and the status line (section 3b).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_wrist_fnc_show
 *
 * Public: No
 */

QGVAR(layer) cutRsc [QGVAR(display), "PLAIN", 0, true];
private _display = uiNamespace getVariable [QGVAR(display), displayNull];
if (isNull _display) exitWith {GVAR(state) = STATE_DOWN};

// The watch is square in pixels: the height from the size setting, the width from it.
private _h = WRIST_BASE_H * safeZoneH * GVAR(size) / PERCENT;
private _w = _h * pixelW / pixelH;
private _wx = safeZoneX + safeZoneW * GVAR(posX) / PERCENT;
private _wy = safeZoneY + safeZoneH * GVAR(posY) / PERCENT;

// The screen circle's centre, and one mockup unit across and down.
GVAR(geom) = [
    _wx + _w * WRIST_SCREEN_CX,
    _wy + _h * WRIST_SCREEN_CY,
    _w * WRIST_SCREEN_R / UNITS,
    _h * WRIST_SCREEN_R / UNITS
];

private _ctrls = createHashMap;
private _content = [];
// A screen control: made, named, placed in mockup units, given its texture.
private _fnc_make = {
    params ["_name", "_class", ["_box", [0, 0, 0, 0]], ["_texture", ""]];
    private _ctrl = _display ctrlCreate [_class, -1];
    if (_texture isNotEqualTo "") then {_ctrl ctrlSetText _texture};
    [_ctrl, _box] call FUNC(place);
    _ctrls set [_name, _ctrl];
    _content pushBack _ctrl;
    _ctrl
};

// The ground, then the watch over it. Neither dims with the backlight.
private _ground = _display ctrlCreate ["RscText", -1];
_ground ctrlSetText "";
[_ground, SCREEN_BOX] call FUNC(place);
_ctrls set ["ground", _ground];
private _face = _display ctrlCreate ["RscPicture", -1];
_face ctrlSetText TEX_FACE;
_face ctrlSetPosition [_wx, _wy, _w, _h];
_face ctrlCommit 0;

// The ring: band, ticks, notch, N, waypoint dots.
["ring", "RscPicture", SCREEN_BOX, TEX_RING] call _fnc_make;
["ticks", "RscPicture", SCREEN_BOX, TEX_TICKS] call _fnc_make;
["notch", "RscPicture", NOTCH_BOX, TEX_NOTCH] call _fnc_make;
["north", "RscPicture", [0, 0, 0, 0], TEX_DISC] call _fnc_make;
["northText", QGVAR(textC)] call _fnc_make;
{
    for "_i" from 0 to (RING_DOTS_MAX - 1) do {
        [format ["%1Edge%2", _x, _i], "RscPicture", [0, 0, 0, 0], TEX_DISC] call _fnc_make;
        [format ["%1%2", _x, _i], "RscPicture", [0, 0, 0, 0], TEX_DISC] call _fnc_make;
    };
} forEach ["wp"];

// Squad: range rings, your arrow, the members.
["range", "RscPicture", SCREEN_BOX, TEX_RANGE] call _fnc_make;
["self", "RscPicture", SELF_BOX, TEX_SELF] call _fnc_make;
for "_i" from 0 to (WRIST_DOTS - 1) do {
    [format ["member%1", _i], "RscPicture", [0, 0, 0, 0], TEX_DISC] call _fnc_make;
    [format ["memberText%1", _i], QGVAR(textC)] call _fnc_make;
};

// Nav: the arrow.
["arrow", "RscPicture", [0, 0, 0, 0], TEX_ARROW] call _fnc_make;

// HALO: the track and the arc's dots, from the top clockwise.
["track", "RscPicture", SCREEN_BOX, TEX_TRACK] call _fnc_make;
for "_i" from 0 to (ARC_DOTS - 1) do {
    private _a = FULL_TURN * _i / ARC_DOTS;
    [format ["arc%1", _i], "RscPicture",
        [ARC_R * sin _a - ARC_DOT_R, -ARC_R * cos _a - ARC_DOT_R, 2 * ARC_DOT_R, 2 * ARC_DOT_R], TEX_DISC] call _fnc_make;
};

// Net: the other nets.
for "_i" from 0 to (NET_ROWS - 1) do {
    [format ["netDot%1", _i], "RscPicture", [0, 0, 0, 0], TEX_DISC] call _fnc_make;
    [format ["netText%1", _i], QGVAR(textL)] call _fnc_make;
    [format ["netTag%1", _i], QGVAR(textR)] call _fnc_make;
};

// The zones; the accent box goes under the accent line.
([ZONE_BOX, "RscText"] call _fnc_make) ctrlSetText "";
{
    [_x, [QGVAR(textC), QGVAR(textR)] select (_x isEqualTo ZONE_RANGE)] call _fnc_make;
} forEach ZONES_TEXT;

// The page dots and the status line.
for "_i" from 0 to (count WRIST_SCREENS - 1) do {
    [format ["page%1", _i], "RscPicture", [0, 0, 0, 0], TEX_DISC] call _fnc_make;
};
["linkDot", "RscPicture", [0, 0, 0, 0], TEX_DISC] call _fnc_make;
["linkWord", QGVAR(textL)] call _fnc_make;
["net", QGVAR(textC)] call _fnc_make;
["talk", "RscPicture", [0, 0, 0, 0], TEX_DISC] call _fnc_make;

GVAR(ctrls) = _ctrls;
GVAR(content) = _content;
GVAR(fade) = -1;

// Conditions true at the moment of raising count as new for HALO and Dive (you
// raise the watch in freefall to read it), not for a waypoint set long ago.
GVAR(autoSeen) = createHashMapFromArray [[SCREEN_NAV, customWaypointPosition isNotEqualTo []]];
GVAR(autoActive) = "";
GVAR(autoFrom) = "";

private _open = [SCREEN_TIME, GVAR(lastScreen)] select (GVAR(openScreen) isEqualTo OPEN_LAST);
[_open, false] call FUNC(setScreen);

if (GVAR(pfh) < 0) then {
    GVAR(pfh) = [{[] call FUNC(tick)}, WRIST_TICK] call CBA_fnc_addPerFrameHandler;
};
[] call FUNC(tick);
