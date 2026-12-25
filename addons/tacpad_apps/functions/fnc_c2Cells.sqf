#include "script_component.hpp"
/*
 * Author: YonV
 * The C2 DRAW section (TAC-BFT docs/layout-cursor-strip/LAYOUT_CURSOR_STRIP.md):
 * a header line and two rows of four cells, drawn under the map tools
 * (FUNC(panelTools)). PHASE LINE, BOUNDARY, AXIS, AREA and POINT
 * start a measure of that type, drawn straight on the map a press a point;
 * UNDO takes the last point back, DONE saves it, DELETE removes the last
 * measure this man made. The type being drawn is the one filled cell.
 *
 * THE MEASURES ARE THE C2 ADDON'S. Every press is handed to
 * <prefix>_c2_fnc_drawAction with the cell's id; the type being drawn is read
 * from <prefix>_c2_drawing. Drawn only where FUNC(c2Can) says so.
 *
 * Arguments:
 * 0: Body <CONTROL>
 * 1: Top of the section in the body, in screen units <NUMBER> (optional, default 0)
 *
 * Return Value:
 * The section's height, in screen units <NUMBER>
 *
 * Example:
 * [_body, _toolsH] call tacbft_tacpad_apps_fnc_c2Cells
 *
 * Public: No
 */

// [label, action id] - the first five are measure types, the last three act
// on the measure being drawn or the last one made.
#define C2_CELLS [ \
    ["PHASE LINE", "phase_line"], ["BOUNDARY", "boundary"], ["AXIS", "axis"], ["AREA", "area"], \
    ["POINT", "point"], ["UNDO", "undo"], ["DONE", "done"], ["DELETE", "delete"] \
]
#define C2_COLS 4
#define C2_DELETE "delete"
// The map tool a measure's points are pressed with.
#define C2_ROUTE_TOOL "route"

params [["_body", controlNull, [controlNull]], ["_top", 0, [0]]];

if (isNull _body) exitWith {0};

([] call EFUNC(tacpad,theme)) params ["_ground", "_ink", "_accent"];

private _w = (ctrlPosition _body) # 2;
private _pad = PAD * HOST_W;
private _padY = PAD * HOST_H;
private _labelSize = TEXT_BODY;
private _cellH = ([_labelSize] call EFUNC(tacpad,textH)) + 2 * _padY;
private _cellW = (_w - 2 * _pad) / C2_COLS;
// A drawing whose ROUTE another map tool ended is no drawing.
private _drawing = ["", missionNamespace getVariable [QEGVAR(c2,drawing), ""]] select ((missionNamespace getVariable [QEGVAR(maptools,tool), ""]) isEqualTo C2_ROUTE_TOOL);

// The header: a rule, and the section's name with the type being drawn.
private _headH = ([TEXT_LABEL] call EFUNC(tacpad,textH)) + _padY;
[_body, [_pad, _top, _w - 2 * _pad, RULE_THIN * pixelH], _ink] call EFUNC(tacpad,drawFill);
private _drawingLabel = (C2_CELLS param [C2_CELLS findIf {(_x # 1) isEqualTo _drawing}, ["", ""]]) # 0;
[
    _body, [_pad, _top + _padY, _w - 2 * _pad, _headH],
    ["C2 DRAW", format ["C2 DRAW - %1: PRESS THE MAP, THEN DONE", _drawingLabel]] select (_drawingLabel isNotEqualTo ""),
    _ink, TEXT_LABEL, true, "left", false, "", true
] call EFUNC(tacpad,drawText);
private _cellsY = _top + _padY + _headH;

{
    _x params ["_label", "_action"];
    private _running = _action isEqualTo _drawing;
    private _delete = _action isEqualTo C2_DELETE;
    private _cx = _pad + (_forEachIndex mod C2_COLS) * _cellW;
    private _cy = _cellsY + floor (_forEachIndex / C2_COLS) * (_cellH + _padY);
    private _boxW = _cellW - _pad;

    if (_running) then {
        [_body, [_cx, _cy, _boxW, _cellH], _ink] call EFUNC(tacpad,drawFill);
    } else {
        [_body, [_cx, _cy, _boxW, _cellH], [_ink, _accent] select _delete, RULE_THICK] call EFUNC(tacpad,drawFrame);
    };
    private _labelInk = switch (true) do {
        case (_running): {_ground};
        case (_delete): {_accent};
        default {_ink};
    };
    [_body, [_cx + _pad, _cy, _boxW - 2 * _pad, _cellH], _label, _labelInk, _labelSize, true, "left", false, "", true] call EFUNC(tacpad,drawText);

    private _hit = [_body, [_cx, _cy, _boxW, _cellH], {
        params ["_ctrl"];
        [_ctrl getVariable [QGVAR(c2Action), ""]] call OPTFUNC(c2,drawAction);
        [] call FUNC(toolsRefresh);
    }] call EFUNC(tacpad,drawHit);
    _hit setVariable [QGVAR(c2Action), _action];
} forEach C2_CELLS;

_cellsY + ceil (count C2_CELLS / C2_COLS) * (_cellH + _padY) + _padY - _top
