#include "script_component.hpp"
/*
 * Author: YonV
 * A walking device's app page laid out as a table (user, 2026-12-20, on the
 * SQUAD and RADIO pages: "UGLY you can do so much better", "you can do better
 * too simple"): a head line - the page's name on the left in bold, what it is
 * showing on the right, dim - over a rule; the rows in columns that line up;
 * a foot line, dim. Each column is its own structured text control the height
 * of the body, so every column's lines fall on the same rows.
 *
 * The view answers what is in the cells, already coloured (structured text);
 * this file only places them. Set only when what it shows changed.
 *
 * Arguments:
 * 0: The layer's display <DISPLAY>
 * 1: The page's area [x, y, w, h] <ARRAY>
 * 2: Text height <NUMBER>
 * 3: The table <HASHMAP>
 *    "head"  [left, right] plain text <ARRAY>
 *    "cols"  [[share of the width where it starts, "left" / "center" / "right"], ...] <ARRAY>
 *    "rows"  [[cell, ...], ...], structured text <ARRAY>
 *    "foot"  plain text <STRING>
 *
 * Return Value:
 * Drawn <BOOL>
 *
 * Example:
 * [_display, _area, _textH, _table] call tacbft_devices_fnc_overlayTable
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]], ["_area", [0, 0, 0, 0], [[]], 4], ["_textH", 0, [0]], ["_table", createHashMap, [createHashMap]]];

if (isNull _display) exitWith {false};
([] call EFUNC(tacpad,theme)) params ["_ground", "_ink"];
private _dim = [_ink # 0, _ink # 1, _ink # 2, OVERLAY_DIM_ALPHA];
private _fnc_hex = {[_this] call EFUNC(tacpad,hexOf)};
private _fnc_safe = {[_this] call EFUNC(tacpad,xmlSafe)};

(_table getOrDefault ["head", ["", ""]]) params [["_left", "", [""]], ["_right", "", [""]]];
private _cols = _table getOrDefault ["cols", [[0, "left"]]];
private _rows = _table getOrDefault ["rows", []];
private _foot = _table getOrDefault ["foot", ""];

private _shown = [_area, _textH, _ground, _ink, _left, _right, _cols, _rows, _foot];
private _ctrls = _display getVariable [QGVAR(pageCtrls), []];
// The back, the head, the rule, the foot, then a control per column.
private _count = 4 + count _cols;
private _whole = (count _ctrls) isEqualTo _count && {(_ctrls findIf {isNull _x}) < 0} && {_display getVariable [QGVAR(pageTable), false]};
if (_whole && {(_display getVariable [QGVAR(pageShown), []]) isEqualTo _shown}) exitWith {true};
_display setVariable [QGVAR(pageShown), _shown];
_display setVariable [QGVAR(pageTable), true];

if (!_whole) then {
    {ctrlDelete _x} forEach _ctrls;
    _ctrls = [
        _display ctrlCreate ["RscText", -1],
        _display ctrlCreate ["RscStructuredText", -1],
        _display ctrlCreate ["RscText", -1],
        _display ctrlCreate ["RscStructuredText", -1]
    ];
    for "_i" from 1 to count _cols do {
        _ctrls pushBack (_display ctrlCreate ["RscStructuredText", -1]);
    };
    _display setVariable [QGVAR(pageCtrls), _ctrls];
};
_ctrls params ["_back", "_head", "_rule", "_footCtrl"];

_area params ["_ax", "_ay", "_aw", "_ah"];
private _padY = _textH * TABLE_PAD_K;
private _padX = _padY * pixelW / pixelH;
private _lineH = _textH * TABLE_LINE_K;
private _innerX = _ax + _padX;
private _innerW = _aw - 2 * _padX;
private _bodyY = _ay + _padY + _lineH + _padY;
private _footY = _ay + _ah - _padY - _lineH;
private _fade = 1 - (GVAR(overlayOpacity) max 0 min 1);

_back ctrlSetPosition _area;
_back ctrlSetBackgroundColor [_ground # 0, _ground # 1, _ground # 2, 1];

_head ctrlSetPosition [_innerX, _ay + _padY, _innerW, _lineH];
_head ctrlSetFontHeight _textH;
_head ctrlSetStructuredText parseText format [
    "<t align='left' font='RobotoCondensedBold' color='%1'>%2</t><t align='right' color='%3'>%4</t>",
    _ink call _fnc_hex, _left call _fnc_safe, _dim call _fnc_hex, _right call _fnc_safe
];

_rule ctrlSetPosition [_innerX, _bodyY - _padY * 0.5, _innerW, pixelH * RULE_THIN];
_rule ctrlSetBackgroundColor [_ink # 0, _ink # 1, _ink # 2, TABLE_RULE_ALPHA];

_footCtrl ctrlSetPosition [_innerX, _footY, _innerW, _lineH];
_footCtrl ctrlSetFontHeight _textH;
_footCtrl ctrlSetStructuredText parseText format ["<t align='left' color='%1'>%2</t>", _dim call _fnc_hex, _foot call _fnc_safe];

{
    _x params [["_start", 0, [0]], ["_align", "left", [""]]];
    private _end = (_cols param [_forEachIndex + 1, [1]]) # 0;
    private _ctrl = _ctrls # (4 + _forEachIndex);
    private _col = _forEachIndex;
    _ctrl ctrlSetPosition [_innerX + _start * _innerW, _bodyY, (_end - _start) * _innerW, _footY - _bodyY];
    _ctrl ctrlSetFontHeight _textH;
    _ctrl ctrlSetStructuredText parseText format ["<t align='%1'>%2</t>", _align, (_rows apply {
        // An empty cell is a space, so the line is still there.
        private _cell = _x param [_col, ""];
        [_cell, " "] select (_cell isEqualTo "")
    }) joinString "<br/>"];
} forEach _cols;

{
    if !(_forEachIndex in [0, 2]) then {_x ctrlSetBackgroundColor [0, 0, 0, 0]};
    _x ctrlSetFade _fade;
    _x ctrlCommit 0;
} forEach _ctrls;

true
