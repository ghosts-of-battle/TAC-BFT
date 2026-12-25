#include "script_component.hpp"
/*
 * Author: YonV
 * Draws a runway on a map control: a coloured box along the heading, lightly
 * filled so the map's own runway shows through, its number at each end (the
 * number you land on from that end), its text at the middle (user, 2026-12-24:
 * "we're just coloring it white ... put a colored box around that ... the
 * proper runway numbers on it"), and, given a touchdown point, the thin approach cone out from
 * it the way aircraft come in from (DESIGN_VIEWS.md section 6). The terrain's
 * runways (FUNC(drawTracks)) and hand-drawn landing strips (FUNC(shapeDraw))
 * both draw through here, so they look the same.
 *
 * Arguments:
 * 0: Map control <CONTROL>
 * 1: Centre <ARRAY>
 * 2: Half width m <NUMBER>
 * 3: Length m <NUMBER>
 * 4: Heading, degrees <NUMBER>
 * 5: Colour RGBA <ARRAY>
 * 6: Text ("" none) <STRING>
 * 7: Touchdown point, [] for no cone <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_map, _centre, 25, 1500, 92, [1, 1, 1, 1], "09 / 27", []] call tacbft_bft_fnc_drawRunway
 *
 * Public: No
 */

params [
    ["_map", controlNull, [controlNull]],
    ["_centre", [0, 0], [[]]],
    ["_halfWidth", RUNWAY_HALF_W, [0]],
    ["_length", 0, [0]],
    ["_heading", 0, [0]],
    ["_colour", GVAR(colourRunway) + [1], [[]]],
    ["_text", "", [""]],
    ["_touch", [], [[]]]
];

_map drawRectangle [_centre, _halfWidth, _length * HALF, _heading, (_colour select [0, 3]) + [(_colour param [3, 1]) * RUNWAY_FILL_ALPHA], RUNWAY_FILL];
_map drawRectangle [_centre, _halfWidth, _length * HALF, _heading, _colour, ""];
// EACH END ITS NUMBER: landing on the heading you come in over the end behind
// the centre, so that end reads the heading's number, the far end the other.
private _fnc_number = {
    private _number = round ((((_this % FULL_TURN) + FULL_TURN) % FULL_TURN) / DEGREES_PER_NUMBER);
    if (_number isEqualTo 0) then {_number = RUNWAY_NUMBERS};
    [_number, 2] call CBA_fnc_formatNumber
};
private _inset = (_length * HALF - _halfWidth * RUNWAY_END_INSET) max 0;
{
    _x params ["_towards", "_lands"];
    [_map, _centre getPos [_inset, _towards], _lands call _fnc_number, _colour, "center"] call FUNC(drawLabel);
} forEach [[_heading + HALF_TURN, _heading], [_heading, _heading + HALF_TURN]];
if (_text isNotEqualTo "") then {
    [_map, _centre, _text, _colour, "center"] call FUNC(drawLabel);
};
if (_touch isNotEqualTo []) then {
    private _back = _heading + HALF_TURN;
    {
        _map drawLine [_touch, _touch getPos [RUNWAY_CONE_LENGTH, _back + _x], _colour];
    } forEach [-RUNWAY_CONE_HALF_DEG, RUNWAY_CONE_HALF_DEG];
};
