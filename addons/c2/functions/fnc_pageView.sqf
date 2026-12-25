#include "script_component.hpp"
/*
 * Author: YonV
 * C2's small-device view (docs/new/DESIGN_OS.md 7.1 and 7.3: "simple,
 * view-only version", the filters carried from 16:10, O45), on the walking
 * devices' C2 page (tacbft_devices_fnc_overlayPage, registered in
 * XEH_postInit):
 *
 *     C2          and the filter the LIST tab set (FUNC(filterMatch))
 *     measures    nearest first, one line each: name, distance, bearing
 *     count       how many pass the filter
 *
 * Arguments:
 * 0: The C2 tile <ARRAY>
 * 1: Lines of text the page has room for <NUMBER>
 * 2: Slot (unused: one list for both devices) <NUMBER>
 * 3: Text colour <ARRAY>
 * 4: Dim colour <ARRAY>
 *
 * Return Value:
 * The page's lines, structured text <ARRAY>
 *
 * Example:
 * [_tile, 12, 0, _ink, _dim] call tacbft_c2_fnc_pageView
 *
 * Public: No
 */

params [["_tile", [], [[]]], ["_room", 0, [0]], "", ["_ink", [], [[]]], ["_dim", [], [[]]]];

private _fnc_hex = {[_this] call EFUNC(tacpad,hexOf)};
private _fnc_safe = {[_this] call EFUNC(tacpad,xmlSafe)};
private _filter = FILTER_NOW;
private _filterName = (FILTERS select ((FILTERS findIf {(_x # 0) isEqualTo _filter}) max 0)) # 1;
private _side = side group player;
private _me = getPosATL player;
private _keyed = [];
{
    if ((_x get "side") isNotEqualTo _side || {!([_x, _filter] call FUNC(filterMatch))}) then {continue};
    private _dist = [[_me # 0, _me # 1], _x get "shape", _x get "points", _x get "size"] call EFUNC(bft,shapeDistance);
    _keyed pushBack [_dist, _forEachIndex, _x];
} forEach ([] call FUNC(measureList));
_keyed sort true;

private _lines = [
    format ["<t font='RobotoCondensedBold' color='%1'>%2</t>  <t color='%3'>%4</t>", _ink call _fnc_hex, VIEW_TITLE, _dim call _fnc_hex, _filterName call _fnc_safe]
];
private _shown = (_room - VIEW_CHROME_LINES) max 1;
{
    _x params ["_dist", "", "_measure"];
    private _anchor = (_measure get "points") param [0, _me];
    private _bearing = round ((_me getDir [_anchor # 0, _anchor # 1, 0]));
    _lines pushBack format ["<t align='left' color='%1'>%2</t>  <t align='left' font='%3' color='%4'>%5</t>",
        _ink call _fnc_hex, ([_measure] call FUNC(measureLabel)) call _fnc_safe,
        FONT_MONO, _dim call _fnc_hex, format [VIEW_RANGE, round _dist, [_bearing, VIEW_BEARING_DIGITS] call CBA_fnc_formatNumber]];
} forEach (_keyed select [0, _shown]);
if (_keyed isEqualTo []) then {
    _lines pushBack format ["<t color='%1'>%2</t>", _dim call _fnc_hex, VIEW_NONE];
};
_lines pushBack format ["<t align='left' color='%1'>%2</t>", _dim call _fnc_hex, format [VIEW_COUNT, count _keyed]];
_lines
