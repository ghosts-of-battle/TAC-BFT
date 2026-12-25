#include "script_component.hpp"
/*
 * Author: YonV
 * THE GRID LAYOUT HELPER (docs/new/DESIGN_OS.md O38): lays a workspace's
 * panels out on a grid in a rectangle, from data. Every workspace built from
 * build step 4 on places its panels with it, so a layout is a list of tracks
 * and cells - the shape a player-built workspace will be stored in (section 6)
 * - and not hand-placed fractions.
 *
 * The spec, a HashMap:
 *     design  [w, h] the rectangle in design units (the class's canvas for a
 *             whole screen: 1600 x 1000, 1008 x 441, 600 x 1000)
 *     cols    column tracks, rows: row tracks - each [GRID_FR, share] (a share
 *             of what the fixed tracks leave), [GRID_UNITS, n] (n design
 *             units) or a plain number (a share)
 *     gap     design units between tracks (optional, default 0)
 *     pad     design units round the edge (optional, default 0)
 *     cells   [[name, col, row, colSpan, rowSpan], ...], 0-based, spans
 *             optional (1); a cell is clipped to the grid
 *
 * Arguments:
 * 0: The rectangle [x, y, w, h] <ARRAY>
 * 1: The spec <HASHMAP>
 *
 * Return Value:
 * Cell name -> [x, y, w, h] <HASHMAP>
 *
 * Example:
 * [_screen, createHashMapFromArray [
 *     ["design", [1600, 1000]],
 *     ["cols", [[GRID_UNITS, 340], [GRID_FR, 1]]],
 *     ["rows", [[GRID_UNITS, 34], 1]],
 *     ["gap", 8],
 *     ["cells", [["bar", 0, 0, 2], ["rail", 0, 1], ["map", 1, 1]]]
 * ]] call tacbft_tacpad_fnc_grid
 *
 * Public: Yes
 */

params [["_rect", [], [[]], 4], ["_spec", createHashMap, [createHashMap]]];
_rect params ["_x0", "_y0", "_w", "_h"];

(_spec getOrDefault ["design", [_w, _h]]) params [["_designW", 1, [0]], ["_designH", 1, [0]]];
private _gap = _spec getOrDefault ["gap", 0];
private _pad = _spec getOrDefault ["pad", 0];
private _cols = [_x0, _w, _w / (_designW max 1), _spec getOrDefault ["cols", [1]], _gap, _pad] call FUNC(gridTracks);
private _rows = [_y0, _h, _h / (_designH max 1), _spec getOrDefault ["rows", [1]], _gap, _pad] call FUNC(gridTracks);

private _cells = createHashMap;
private _lastCol = count _cols - 1;
private _lastRow = count _rows - 1;
if (_lastCol < 0 || _lastRow < 0) exitWith {_cells};
{
    _x params [["_name", "", [""]], ["_col", 0, [0]], ["_row", 0, [0]], ["_colSpan", 1, [0]], ["_rowSpan", 1, [0]]];
    if (_name isEqualTo "" || _col > _lastCol || _row > _lastRow) then {
        WARNING_3("grid: cell '%1' at column %2, row %3 is outside the grid",_name,_col,_row);
        continue;
    };
    private _c1 = (_col + (_colSpan max 1) - 1) min _lastCol;
    private _r1 = (_row + (_rowSpan max 1) - 1) min _lastRow;
    (_cols select _col) params ["_cx"];
    (_rows select _row) params ["_cy"];
    (_cols select _c1) params ["_ex", "_ew"];
    (_rows select _r1) params ["_ey", "_eh"];
    _cells set [_name, [_cx, _cy, _ex + _ew - _cx, _ey + _eh - _cy]];
} forEach (_spec getOrDefault ["cells", []]);
_cells
