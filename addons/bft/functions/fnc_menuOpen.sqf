#include "script_component.hpp"
/*
 * Author: YonV
 * Opens a track's icon menu beside it, on the map's own display
 * (DESIGN_BFT_UI.md section 8): the track's name on top, one row per action
 * (FUNC(menuActions)). The DETAILS and MARKER pages open in the same box,
 * with BACK. MARKER is TYPE, SIZE and NOTE (section 8.2); NOTE is a line to
 * type in and SAVE.
 *
 * Arguments:
 * 0: Map control <CONTROL>
 * 1: Hit [id, kind, object, pos] <ARRAY>
 * 2: Screen point it opens beside [x, y] <ARRAY>
 * 3: Page: "" actions, "details", "marker", "type", "size" or "note" <STRING> (optional, default "")
 *
 * Return Value:
 * The menu <CONTROL>
 *
 * Example:
 * [_map, _hit, [_x, _y]] call tacbft_bft_fnc_menuOpen
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]], ["_hit", [], [[]]], ["_point", [0, 0], [[]], 2], ["_page", "", [""]]];

[] call FUNC(menuClose);
if (isNull _map || _hit isEqualTo []) exitWith {controlNull};
private _display = ctrlParent _map;
_hit params ["_id", "_kind"];

// [action, label, enabled, data]; an action of "" is a plain line.
private _more = ACT_LABELS_MORE;
private _rows = switch (_page) do {
    case ACT_DETAILS: {([_hit] call FUNC(details)) apply {["", _x, true, ""]}};
    case ACT_MARKER: {[ACT_TYPE, ACT_SIZE, ACT_NOTE] apply {[_x, _more get _x, true, ""]}};
    case ACT_TYPE: {MARKER_TYPES apply {[ACT_TYPE, toUpper _x, true, _x]}};
    case ACT_SIZE: {
        private _sizes = [];
        {_sizes pushBack [ACT_SIZE, _x, true, str _forEachIndex]} forEach ECHELON_NAMES;
        _sizes
    };
    // The edit box sits on the first row; SAVE reads it.
    case ACT_NOTE: {[["", "", true, ""], [ACT_NOTE, "SAVE", true, "save"]]};
    default {([_hit] call FUNC(menuActions)) apply {_x + [""]}};
};
if (_page isNotEqualTo "") then {_rows pushBack ["back", "BACK", true, ""]};

private _rec = [_id] call FUNC(trackById);
private _title = toUpper (_rec param [TRACK_CALLSIGN, ""]);
if (_title isEqualTo "") then {_title = toUpper _kind};

private _scale = missionNamespace getVariable [QEGVAR(tacpad,uiScale), 1];
private _rowH = MENU_ROW_PX * pixelH * _scale;
private _padX = MENU_PAD_PX * pixelW * _scale;
private _w = MENU_W_PX * pixelW * _scale * ([1, MENU_DETAILS_W] select (_page in [ACT_DETAILS, ACT_NOTE]));
private _h = _rowH * (count _rows + 1);

// Beside the point, kept inside the map.
(ctrlPosition _map) params ["_mx", "_my", "_mw", "_mh"];
_point params ["_px", "_py"];
private _gx = _px + MENU_HIT_PX * pixelW;
if (_gx + _w > _mx + _mw) then {_gx = _px - MENU_HIT_PX * pixelW - _w};
private _gy = (_py - _rowH / 2) max _my min (_my + _mh - _h);

private _group = _display ctrlCreate [QEGVAR(tacpad,panel), -1];
_group ctrlSetPosition [_gx max _mx, _gy, _w, _h];
_group ctrlCommit 0;
uiNamespace setVariable [QGVAR(menu), _group];

private _ground = +(["ground"] call EFUNC(tacpad,theme));
_ground set [3, 1];
private _ink = ["ink"] call EFUNC(tacpad,theme);
private _dim = ["dim"] call EFUNC(tacpad,theme);
private _selected = GVAR(colourSelected) select [0, 3];
_selected pushBack 1;

[_group, [0, 0, _w, _h], _ground] call EFUNC(tacpad,drawFill);
[_group, [0, 0, _w, _h], _selected] call EFUNC(tacpad,drawFrame);
[_group, [_padX, 0, _w - 2 * _padX, _rowH], _title, _selected, MENU_HEAD_TEXT, true] call EFUNC(tacpad,drawText);

{
    _x params ["_act", "_label", "_enabled", "_data"];
    private _rect = [_padX, _rowH * (_forEachIndex + 1), _w - 2 * _padX, _rowH];
    private _font = ["", FONT_MONO] select (_act isEqualTo "");
    [_group, _rect, _label, [_dim, _ink] select _enabled, MENU_TEXT, false, "left", false, _font] call EFUNC(tacpad,drawText);
    if (_act isEqualTo "" || !_enabled) then {continue};
    private _btn = [_group, _rect, {
        params ["_ctrl"];
        [
            _ctrl getVariable QGVAR(act),
            _ctrl getVariable QGVAR(data),
            _ctrl getVariable QGVAR(hit),
            _ctrl getVariable QGVAR(map),
            _ctrl getVariable QGVAR(point)
        ] call FUNC(menuAct);
    }] call EFUNC(tacpad,drawHit);
    _btn setVariable [QGVAR(act), _act];
    _btn setVariable [QGVAR(data), _data];
    _btn setVariable [QGVAR(hit), _hit];
    _btn setVariable [QGVAR(map), _map];
    _btn setVariable [QGVAR(point), _point];
} forEach _rows;

// NOTE: the line to type in, on the first row, holding the note there now.
if (_page isEqualTo ACT_NOTE) then {
    [_group, [_padX, _rowH, _w - 2 * _padX, _rowH], _dim] call EFUNC(tacpad,drawFrame);
    private _box = _display ctrlCreate [QEGVAR(tacpad,input), -1, _group];
    _box ctrlSetPosition [_padX, _rowH, _w - 2 * _padX, _rowH];
    _box ctrlSetTextColor _ink;
    _box ctrlSetFontHeight ([] call EFUNC(tacpad,fontH));
    _box ctrlSetText (_rec param [TRACK_NOTE, ""]);
    _box ctrlCommit 0;
    ctrlSetFocus _box;
    uiNamespace setVariable [QGVAR(noteBox), _box];
};

_group
