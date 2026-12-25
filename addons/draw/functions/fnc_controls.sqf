#include "script_component.hpp"
/*
 * Author: YonV
 * The CONTROL drop-down (docs/new/DESIGN_OS.md section 7.2, O21-O23): NONE,
 * then every control type the tool can carry - a point on a marker, a line on
 * LINE / FREE, an area on SQUARE / CIRCLE (CfgTacbftMeasures draw[]),
 * by name.
 *
 * Arguments:
 * 0: Tool, one of TOOLS_DRAW <STRING>
 *
 * Return Value:
 * Controls [[type id, label, meaning], ...], NONE first as "" <ARRAY>
 *
 * Example:
 * ["LINE"] call tacbft_draw_fnc_controls
 *
 * Public: No
 */

params [["_tool", "", [""]]];

private _controls = [];
{
    if !(_tool in (_y getOrDefault ["draw", []])) then {continue};
    private _name = _y getOrDefault ["displayname", toUpper _x];
    private _short = _y getOrDefault ["short", ""];
    private _label = [_name, format ["%1 (%2)", _name, _short]] select (_short isNotEqualTo "" && _short isNotEqualTo _name);
    _controls pushBack [_label, _x, _y getOrDefault ["meaning", ""]];
} forEach ([] call EFUNC(bft,measureTypes));
_controls sort true;
[["", CONTROL_NONE, ""]] + (_controls apply {[_x # 1, _x # 0, _x # 2]})
