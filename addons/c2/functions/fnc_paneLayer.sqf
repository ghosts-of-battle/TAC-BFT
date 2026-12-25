#include "script_component.hpp"
/*
 * Author: YonV
 * C2's layer on MAP FIRST's map while it is open (docs/new/PLAN_ATAK_STYLE.md
 * step 15). The measures themselves are on the map already (the BFT's
 * MEASURES layer); the one picked in the LIST tab (GVAR(listPick)) is drawn
 * over them in the accent - its outline, or its line - and ringed at its
 * first point with its name and range and bearing from you.
 *
 * Arguments:
 * 0: The map <CONTROL>
 *
 * Return Value:
 * Things to draw, as tacbft_tacpad_fnc_registerPaneLayer has them <ARRAY>
 *
 * Example:
 * [_map] call tacbft_c2_fnc_paneLayer
 *
 * Public: No
 */

if (GVAR(listPick) isEqualTo "") exitWith {[]};
private _measure = [GVAR(listPick)] call FUNC(measureGet);
if (count _measure == 0) exitWith {[]};
private _shape = _measure getOrDefault ["shape", ""];
private _points = _measure getOrDefault ["points", []];
if (_points isEqualTo []) exitWith {[]};

private _items = [];
if !(_shape in PANE_SHAPES_SPOT) then {
    private _open = _shape in PANE_SHAPES_OPEN;
    private _path = if (_open) then {_points} else {[_shape, _points, _measure getOrDefault ["size", 0]] call EFUNC(bft,shapeOutline)};
    private _n = count _path;
    for "_i" from 0 to (_n - ([1, 2] select _open)) do {
        _items pushBack ["line", _path select _i, _path select ((_i + 1) % _n)];
    };
};
_items pushBack ["pick", _points select 0, [_measure] call FUNC(measureLabel)];
_items
