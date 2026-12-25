#include "script_component.hpp"
/*
 * Author: YonV
 * A reading: its name dim on the left, the value on the right, a rule under.
 *
 * Arguments:
 * 0: Parent <CONTROL>
 * 1: Top <NUMBER>
 * 2: Width <NUMBER>
 * 3: Row height <NUMBER>
 * 4: Name <STRING>
 * 5: Value <STRING>
 * 6: Value colour, [] for the theme's ink <ARRAY> (optional, default [])
 *
 * Return Value:
 * The top of the next row <NUMBER>
 *
 * Example:
 * _top = [_body, _top, _w, _rowH, "GRID", "041 118"] call tacbft_app_adminpanel_fnc_row
 *
 * Public: No
 */

params [["_parent", controlNull, [controlNull]], ["_top", 0, [0]], ["_w", 0, [0]], ["_rowH", 0, [0]], ["_name", "", [""]], ["_value", "", [""]], ["_rgba", [], [[]]]];

if (_rgba isEqualTo []) then {_rgba = ["ink"] call EFUNC(tacpad,theme)};
[_parent, [0, _top, _w * 0.5, _rowH], _name, ["dim"] call EFUNC(tacpad,theme), TEXT_LABEL, true] call EFUNC(tacpad,drawText);
[_parent, [_w * 0.4, _top, _w * 0.6, _rowH], _value, _rgba, TEXT_BODY, false, "right", false, FONT_MONO] call EFUNC(tacpad,drawText);
[_parent, [0, _top + _rowH - pixelH, _w, pixelH], ["line"] call EFUNC(tacpad,theme)] call EFUNC(tacpad,drawFill);
_top + _rowH
