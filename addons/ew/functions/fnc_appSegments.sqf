#include "script_component.hpp"
/*
 * Author: YonV
 * A segmented control in the EW app: the width shared equally between its
 * cells, each one FUNC(appButton) - the picked one the accent block, the
 * rest outlined, a disabled one dim with no press. The cell's data is hung on
 * its hit for the handler.
 *
 * Arguments:
 * 0: Parent <CONTROL>
 * 1: Position [x, y, w, h] <ARRAY>
 * 2: Cells [[label, selected, data, enabled], ...] <ARRAY>
 * 3: Handler, called with [hit control] <CODE>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_body, [_x, _y, _w, _h], [["OMNI", true, ["pattern", "omni"], true]], _fnc_send] call tacbft_ew_fnc_appSegments
 *
 * Public: No
 */

params [
    ["_parent", controlNull, [controlNull]],
    ["_pos", [0, 0, 0, 0], [[]], 4],
    ["_cells", [], [[]]],
    ["_handler", {}, [{}]]
];

if (isNull _parent || {_cells isEqualTo []}) exitWith {};

_pos params ["_x0", "_y0", "_w", "_h"];
private _pad = PAD * HOST_W;
private _cellW = (_w + _pad) / count _cells;

{
    _x params [["_label", ""], ["_selected", false], ["_data", ""], ["_enabled", true]];
    [_parent, [_x0 + _forEachIndex * _cellW, _y0, _cellW - _pad, _h], _label, _selected, _handler, _data, _enabled] call FUNC(appButton);
} forEach _cells;
