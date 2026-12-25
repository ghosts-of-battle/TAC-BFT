#include "script_component.hpp"
/*
 * Author: YonV
 * Puts a dot (the disc texture) on the watch screen: its centre and radius in
 * the mockup's units, its colour, shown or hidden.
 *
 * Arguments:
 * 0: Control <CONTROL>
 * 1: Centre x <NUMBER>
 * 2: Centre y <NUMBER>
 * 3: Radius <NUMBER>
 * 4: RGBA <ARRAY>
 * 5: Shown (optional, default true) <BOOL>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_ctrl, -30, -62, 3.5, _green] call tacbft_wrist_fnc_disc
 *
 * Public: No
 */

params [
    ["_ctrl", controlNull, [controlNull]],
    ["_x", 0, [0]],
    ["_y", 0, [0]],
    ["_r", 0, [0]],
    ["_rgba", [1, 1, 1, 1], [[]], 4],
    ["_shown", true, [false]]
];

if (isNull _ctrl) exitWith {};

_ctrl ctrlShow _shown;
if (!_shown) exitWith {};
_ctrl ctrlSetTextColor _rgba;
[_ctrl, [_x - _r, _y - _r, 2 * _r, 2 * _r]] call FUNC(place);
