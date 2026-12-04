#include "script_component.hpp"
/*
 * Author: YonV
 * A stepper in the EW app: "<  value  >" in one outlined box, the arrows at
 * its ends and the value in the monospace between them. A dead stepper - or a
 * dead arrow, whose data is [] - is drawn dim and takes no press; a stepper
 * that is not live (AZIMUTH on an omni set) still says what it holds.
 *
 * Arguments:
 * 0: Parent <CONTROL>
 * 1: Position [x, y, w, h] <ARRAY>
 * 2: Value shown <STRING>
 * 3: The back arrow's data, [] for none <ARRAY>
 * 4: The forward arrow's data, [] for none <ARRAY>
 * 5: Live <BOOL>
 * 6: Handler, called with [hit control] <CODE>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_body, [_x, _y, _w, _h], "VHF", ["band", "SAT"], ["band", "UHF"], true, _fnc_send] call tacbft_ew_fnc_appStepper
 *
 * Public: No
 */

params [
    ["_parent", controlNull, [controlNull]],
    ["_pos", [0, 0, 0, 0], [[]], 4],
    ["_shown", "", [""]],
    ["_prev", [], [[]]],
    ["_next", [], [[]]],
    ["_live", true, [false]],
    ["_handler", {}, [{}]]
];

if (isNull _parent) exitWith {};

_pos params ["_x0", "_y0", "_w", "_h"];

private _ink = ["ink"] call EFUNC(tacpad,theme);
private _line = ["line"] call EFUNC(tacpad,theme);
private _dim = ["dim"] call EFUNC(tacpad,theme);

private _arrowW = (_h * pixelW / pixelH * STEPPER_ARROW_K) min (_w / 2);

[_parent, _pos, [_line, _ink] select _live, RULE_THIN] call EFUNC(tacpad,drawFrame);
[_parent, [_x0 + _arrowW, _y0, _w - 2 * _arrowW, _h], _shown, [_dim, _ink] select _live, TEXT_BODY, true, "center", false, FONT_MONO] call EFUNC(tacpad,drawText);

{
    _x params ["_ax", "_glyph", "_data"];
    private _on = _live && {_data isNotEqualTo []};
    private _cell = [_ax, _y0, _arrowW, _h];
    [_parent, _cell, _glyph, [_dim, _ink] select _on, TEXT_BODY, true, "center"] call EFUNC(tacpad,drawText);
    if (_on) then {
        private _hit = [_parent, _cell, _handler] call EFUNC(tacpad,drawHit);
        _hit setVariable [QGVAR(data), _data];
    };
} forEach [[_x0, ARROW_PREV, _prev], [_x0 + _w - _arrowW, ARROW_NEXT, _next]];
