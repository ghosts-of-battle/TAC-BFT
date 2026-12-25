#include "script_component.hpp"
/*
 * Author: YonV
 * A section's heading, dim, over its rows.
 *
 * Arguments:
 * 0: Parent <CONTROL>
 * 1: Top <NUMBER>
 * 2: Width <NUMBER>
 * 3: Row height <NUMBER>
 * 4: The words <STRING>
 *
 * Return Value:
 * The top of the next row <NUMBER>
 *
 * Example:
 * _top = [_body, _top, _w, _rowH, "MOVE"] call tacbft_app_adminpanel_fnc_heading
 *
 * Public: No
 */

params [["_parent", controlNull, [controlNull]], ["_top", 0, [0]], ["_w", 0, [0]], ["_rowH", 0, [0]], ["_text", "", [""]]];

[_parent, [0, _top, _w, _rowH], _text, ["dim"] call EFUNC(tacpad,theme), TEXT_LABEL, true] call EFUNC(tacpad,drawText);
_top + _rowH
