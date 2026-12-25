#include "script_component.hpp"
/*
 * Author: YonV
 * The MAP TOOLS strip: the front end for tacbft_maptools, on the vanilla map and
 * on the tablet's screen alike. A four-across grid of outlined cells.
 *
 * THE TOOLS ARE OURS. Ruler, protractor, mark, grid, viewshed, route, rings
 * and LOS are tacbft_maptools' (see its README); this panel only starts and
 * stops them, and hangs them on the host's map (OPTFUNC(maptools,attach)) so
 * they draw and take clicks on whichever map the suite is on. There is no
 * other mod behind it, so there is no dimmed state: the panel exists when
 * the addon does - see the registration in XEH_preInit.
 *
 * Eight cells are TOGGLES - press to start, press again to stop, and the
 * running one inverts to an ink fill so the strip says what is on. Two are
 * momentary: CENTRE puts the map back on the player and leaves the running
 * tool alone, and CLEAR, the one accent-outlined cell, wipes what the tools
 * drew. GO TO GRID (user, 2026-10-30) is a grid box and a GO cell in the
 * cells the last row leaves free. CANCEL on the title bar stops the running
 * tool without the player having to know which one it was.
 *
 * THE FULL GRID, ALWAYS (user, 2026-11-01: "like the old buttons better").
 * The review's R5 folded the strip to one row of short marks (CTR RUL PRO ...)
 * until a tool was opened; seen in game, the user reversed it.
 *
 * CENTRE IS FIRST because it is the one pressed most. A man looking at his own
 * map has usually panned away from himself.
 *
 * C2 DRAW IS A SECTION UNDER THE TOOLS (docs/layout-cursor-strip,
 * 2026-12-04; FUNC(c2Cells)), where the C2 addon is loaded and the man may
 * make measures. Its height comes out of the reader under the panel.
 *
 * Arguments:
 * 0: Body <CONTROL>
 * 1: Panel id, "" for a body that is not a panel <STRING>
 * 2: With the C2 draw section <BOOL> (optional, default true)
 *
 * Return Value:
 * The height drawn, in screen units <NUMBER>
 *
 * Public: No
 */

// The two momentary cells' ids. Everything else is a tacbft_maptools tool id.
#define TOOLS_CENTRE "centre"
#define TOOLS_CLEAR "clear"
// What the empty grid box says until something is typed in it.
#define TOOLS_GRID_HINT "GRID REF"

params [["_body", controlNull, [controlNull]], ["_id", "", [""]], ["_withC2", true, [true]]];

if (isNull _body) exitWith {0};

{ctrlDelete _x} forEach (allControls (ctrlParent _body) select {(ctrlParentControlsGroup _x) isEqualTo _body});

([] call EFUNC(tacpad,theme)) params ["_ground", "_ink", "_accent", "_line"];

// Wherever the strip is drawn is the map the tools work on. Once per control.
[(ctrlParent _body) displayCtrl IDC_HOST_MAP] call OPTFUNC(maptools,attach);

private _w = (ctrlPosition _body) # 2;
private _pad = PAD * HOST_W;
private _padY = PAD * HOST_H;

// [label, id]. Rows of four; the last row's free cells take GO TO GRID.
private _tools = [
    ["CENTRE", TOOLS_CENTRE],
    ["RULER", "ruler"],
    ["PROTRACTOR", "protractor"],
    ["ROUTE", "route"],
    ["ROAD", "road"],
    ["GRID", "grid"],
    ["VIEWSHED", "viewshed"],
    ["RINGS", "rings"],
    ["LOS", "los"]
];
_tools pushBack ["CLEAR", TOOLS_CLEAR];

private _runningTool = missionNamespace getVariable [QEGVAR(maptools,tool), ""];

// CANCEL LIVES ON THE TITLE BAR - the user's ask: it had a grid row to itself
// once. Drawn into the GROUP's header, over the meta slot the strip never uses
// for a readout - so the header's live word (notes, 2026-10-30) is the running
// tool's name on the CANCEL cell: CANCEL RULER.
private _entry = (missionNamespace getVariable [QEGVAR(tacpad,open), createHashMap]) getOrDefault [_id, []];
_entry params [["_group", controlNull]];
if (!isNull _group) then {
    (ctrlPosition _group) params ["", "", "_gw"];
    private _headerH = HEADER_H * EGVAR(tacpad,textScale) * EGVAR(tacpad,uiScale) * HOST_H;
    // FITTED TO THE HEADER (user, 2026-12-04: "the cancel button needs to fit
    // better"): the cell is its label's line, never taller than the header
    // less a rule's air each side, and stands in the header's middle; the
    // label is set smaller when the running tool's name makes it too wide.
    private _offW = _gw * TOOLS_CANCEL_W_K;
    private _offX = _gw - _offW - _pad - RULE_THICK * pixelW;
    private _offH = ([TEXT_BODY] call EFUNC(tacpad,textH)) min (_headerH - 2 * RULE_THICK * pixelH);
    private _offRect = [_offX, RULE_THICK * pixelH + (_headerH - _offH) * 0.5, _offW, _offH];

    // ONE CANCEL CELL (user, 2026-12-04: "10 cancels on top of each other"):
    // the header is the group's, not the body's, so the clear above never
    // reached the last cell and every rebuild drew another over it. The
    // cell's controls are kept on the group and deleted first.
    {ctrlDelete _x} forEach (_group getVariable [QGVAR(toolsCancel), []]);
    private _cancel = [_group, _offRect, _accent, RULE_THIN] call EFUNC(tacpad,drawFrame);
    _cancel pushBack ([_group, _offRect, format ["CANCEL%1", ["", " " + toUpper _runningTool] select (_runningTool isNotEqualTo "")], _accent, TEXT_BODY, true, "center", false, FONT_MONO, true] call EFUNC(tacpad,drawText));
    _cancel pushBack ([_group, _offRect, {
        [] call OPTFUNC(maptools,stop);
        [] call FUNC(toolsRefresh);
    }] call EFUNC(tacpad,drawHit));
    _group setVariable [QGVAR(toolsCancel), _cancel];
};

private _cols = 4;
private _rows = ceil (count _tools / _cols);
private _cellW = (_w - 2 * _pad) / _cols;

// SIZED OFF THE LABEL, not off a row. A fixed fraction of ROW_H is a gamble on
// the player's UI scale: at anything above the default the label was taller than
// the cell and the cell's own bottom edge was drawn straight through the middle
// of the word. The box is the line plus a pad, so it fits at any scale.
private _labelSize = TEXT_BODY;
private _cellH = ([_labelSize] call EFUNC(tacpad,textH)) + 2 * _padY;

{
    _x params ["_label", "_tool"];

    private _clear = _tool isEqualTo TOOLS_CLEAR;
    private _running = _tool isEqualTo _runningTool;

    private _cx = _pad + (_forEachIndex mod _cols) * _cellW;
    private _cy = _padY + floor (_forEachIndex / _cols) * (_cellH + _padY);

    // Cells sit in the grid with a gap, so the outlines never double up into a
    // 4px rule where two of them meet.
    private _boxW = _cellW - _pad;

    // The running tool is the one filled cell - the design's pressed state, held
    // rather than momentary, because the tool is still on the map.
    if (_running) then {
        [_body, [_cx, _cy, _boxW, _cellH], _ink] call EFUNC(tacpad,drawFill);
    } else {
        [_body, [_cx, _cy, _boxW, _cellH], [_ink, _accent] select _clear, RULE_THICK] call EFUNC(tacpad,drawFrame);
    };

    private _labelInk = switch (true) do {
        case (_running): {_ground};
        case (_clear): {_accent};
        default {_ink};
    };
    [_body, [_cx + _pad, _cy, _boxW - 2 * _pad, _cellH], _label, _labelInk, _labelSize, true] call EFUNC(tacpad,drawText);

    private _hit = [_body, [_cx, _cy, _boxW, _cellH], {
        params ["_ctrl"];

        private _tool = _ctrl getVariable [QGVAR(tool), ""];
        private _map = (ctrlParent _ctrl) displayCtrl IDC_HOST_MAP;

        // ANY CELL PRESSED ENDS THE RUNNING TOOL (user, 2026-12-04: "touching
        // a new tool button should count as a cancel"). Starting a tool
        // already ended the last one; CENTRE and CLEAR did not.
        if (_tool in [TOOLS_CENTRE, TOOLS_CLEAR]) then {[] call OPTFUNC(maptools,stop)};
        switch (_tool) do {
            case TOOLS_CENTRE: {[_map] call OPTFUNC(maptools,centre)};
            case TOOLS_CLEAR: {[] call OPTFUNC(maptools,clear)};
            default {[_tool] call OPTFUNC(maptools,start)};
        };

        // Next frame (FUNC(toolsRefresh)): the rebuild deletes this very
        // button, so it is deferred out of its own handler.
        [] call FUNC(toolsRefresh);
    }] call EFUNC(tacpad,drawHit);
    _hit setVariable [QGVAR(tool), _tool];
} forEach _tools;

// GO TO GRID (user, 2026-10-30): a grid box and a GO cell in the two cells
// the last row leaves free - a row of their own when it leaves fewer. The
// typed text lives in uiNamespace: the strip is rebuilt on every press.
private _free = _cols - ((count _tools) mod _cols);
if (_free isEqualTo _cols) then {_free = 0};
private _goRow = _rows - 1;
private _goCol = _cols - _free;
if (_free < 2) then {
    _goRow = _rows;
    _goCol = 0;
    _rows = _rows + 1;
};
private _gx = _pad + _goCol * _cellW;
private _gy = _padY + _goRow * (_cellH + _padY);
private _goW = _cellW - _pad;
// NO EMPTY CELL (review 2026-11-01, item 3.2: "the MAP TOOLS grid has an
// empty cell"). The grid box was an edit with a faint outline and nothing in
// it - a hole in the grid. It is outlined in the ink like its neighbours and
// says what goes in it until something is typed; the hint sits under the box,
// so the box keeps the click and the focus.
[_body, [_gx, _gy, _goW, _cellH], _ink, RULE_THICK] call EFUNC(tacpad,drawFrame);
private _typed = uiNamespace getVariable [QGVAR(toolsGrid), ""];
private _hint = [_body, [_gx + _pad, _gy, _goW - 2 * _pad, _cellH], TOOLS_GRID_HINT, ["dim"] call EFUNC(tacpad,theme), _labelSize, true] call EFUNC(tacpad,drawText);
_hint ctrlShow (_typed isEqualTo "");
private _box = (ctrlParent _body) ctrlCreate [QEGVAR(tacpad,input), -1, _body];
_box ctrlSetPosition [_gx + _pad, _gy, _goW - 2 * _pad, _cellH];
_box ctrlSetBackgroundColor [0, 0, 0, 0];
_box ctrlSetTextColor _ink;
_box ctrlSetFontHeight ([] call EFUNC(tacpad,fontH));
_box ctrlSetText _typed;
_box ctrlSetTooltip "A grid - 6, 8 or 10 figures - then GO: the map goes there.";
_box ctrlCommit 0;
_box setVariable [QGVAR(toolsHint), _hint];
_box ctrlAddEventHandler ["KeyUp", {
    params ["_ctrl"];
    uiNamespace setVariable [QGVAR(toolsGrid), ctrlText _ctrl];
    (_ctrl getVariable [QGVAR(toolsHint), controlNull]) ctrlShow ((ctrlText _ctrl) isEqualTo "");
    false
}];
private _gox = _gx + _cellW;
[_body, [_gox, _gy, _goW, _cellH], _ink, RULE_THICK] call EFUNC(tacpad,drawFrame);
[_body, [_gox + _pad, _gy, _goW - 2 * _pad, _cellH], "GO TO GRID", _ink, _labelSize, true] call EFUNC(tacpad,drawText);
[_body, [_gox, _gy, _goW, _cellH], {
    params ["_ctrl"];
    private _map = (ctrlParent _ctrl) displayCtrl IDC_HOST_MAP;
    [] call OPTFUNC(maptools,stop);
    if !([_map, uiNamespace getVariable [QGVAR(toolsGrid), ""]] call OPTFUNC(maptools,goTo)) then {
        ["MAP TOOLS", "That is not a grid on this map.", "high"] call EFUNC(messaging,notify);
    };
    [] call FUNC(toolsRefresh);
}] call EFUNC(tacpad,drawHit);

private _height = _rows * (_cellH + _padY) + 2 * _padY;
// C2 DRAW (docs/layout-cursor-strip): a section under the tools, for the men
// who may make measures, where the C2 addon is loaded (FUNC(c2Cells)).
if (_withC2 && {[] call FUNC(c2Can)}) then {
    _height = _height + ([_body, _height] call FUNC(c2Cells));
};
[_id, 0, _height / HOST_H] call EFUNC(tacpad,fit);

_height
