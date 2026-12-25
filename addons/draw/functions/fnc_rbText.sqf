#include "script_component.hpp"
/*
 * Author: YonV
 * A range and bearing between two points (step 7): range in metres (km past
 * a thousand), bearing from the first in degrees and mils.
 *
 * Arguments:
 * 0: From [x, y] <ARRAY>
 * 1: To [x, y] <ARRAY>
 *
 * Return Value:
 * Text, e.g. "640 M - 031° / 0551" <STRING>
 *
 * Example:
 * [_a, _b] call tacbft_draw_fnc_rbText
 *
 * Public: Yes
 */

params [["_from", [0, 0], [[]]], ["_to", [0, 0], [[]]]];

private _range = _from distance2D _to;
private _brg = round (_from getDir _to) % RB_DEGREES;
format [RB_LABEL,
    [format ["%1 M", round _range], format ["%1 KM", (round (_range / 100)) / 10]] select (_range >= RB_KM),
    [_brg, 3] call CBA_fnc_formatNumber,
    toString [176],
    [round (_brg * RB_MILS / RB_DEGREES) % RB_MILS, 4] call CBA_fnc_formatNumber
]
