#include "script_component.hpp"
/*
 * Author: YonV
 * TAC//C2's MAP AND DRAW tab: pick a control (drop-down), draw it with the map TOOLS' ROUTE
 * (press the points on the map: a line two or more, an area three or more, a
 * point one), name it, save. The C2 DRAW cells under MAP TOOLS do the same
 * from the map (FUNC(drawAction)). Leaders draw; the rest are told so.
 *
 * On a list host (HOST_LIST, the ATAK's pane) every step is its own lines,
 * full width: the label, then the drop-down, the line or the key under it.
 *
 * Arguments:
 * 0: App body <CONTROL>
 * 1: The tab's area [x, y, w, h], relative to the body <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_body, _area] call tacbft_c2_fnc_appDraw
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_area", [], [[]], 4]];

if (isNull _body) exitWith {};
_area params ["_x0", "_y0", "_w"];
([] call EFUNC(tacpad,theme)) params ["", "_ink", "", "_line"];
private _muted = ["muted"] call EFUNC(tacpad,theme);
private _rowH = ROW_H * EGVAR(tacpad,textScale) * EGVAR(tacpad,uiScale) * HOST_H;
private _pad = PAD * HOST_W;
private _padY = PAD * HOST_H;
private _list = HOST_LIST;
if (_list) then {
    _rowH = LIST_ROW_ONE;
    _pad = LIST_PAD_X;
    _padY = LIST_GAP_Y;
};
private _y = _y0 + _padY;

// THE BFT BAR (TAC-BFT docs/DESIGN_BFT_UI.md section 14): on a full-size
// tablet this tab opens the BFT with the bar on the tool picked; a line or
// shape tagged there is a measure here (tacbft_draw_fnc_srvC2).
private _device = missionNamespace getVariable [QEGVAR(devices,device), ""];
private _full = _device isNotEqualTo "" && {!isNil QEFUNC(devices,deviceClass)} && {([_device] call OPTFUNC(devices,deviceClass)) isEqualTo BOARD_DEVICE_CLASS};
if (_full && {missionNamespace getVariable [QEGVAR(draw,on), false]} && {!isNil QEFUNC(draw,openBar)}) exitWith {
    [_body, [_x0 + _pad, _y, _w, _rowH], ["DRAW ON THE BFT - PICK A TOOL, DRAW, PICK ITS CONTROL, PLACE", WORD_DRAW_TIP] select _list, _muted, TEXT_LABEL, true] call EFUNC(tacpad,drawText);
    _y = _y + _rowH + _padY;
    private _tools = ["LINE", "SQUARE", "CIRCLE", "FREE"];
    // A list host: LIST_KEYS_PER_ROW to a row, the rows under each other.
    private _perRow = [count _tools, LIST_KEYS_PER_ROW] select _list;
    private _cellW = (_w - _pad) / _perRow;
    {
        [_body, [_x0 + _pad + (_forEachIndex mod _perRow) * _cellW, _y + floor (_forEachIndex / _perRow) * (_rowH + _padY), _cellW - _pad, _rowH], _x, "fill", {
            params ["_ctrl"];
            [_ctrl getVariable [QEGVAR(tacpad_apps,pageData), "LINE"]] call OPTFUNC(draw,openBar);
        }, _x] call EFUNC(tacpad_apps,appPageButton);
    } forEach _tools;
};

if !([player] call FUNC(canEdit)) exitWith {
    if (_list) exitWith {
        [_body, [_x0 + _pad, _y, _w - 2 * _pad, _rowH], WORD_DRAW_LEADERS, _muted, TEXT_BODY, true] call EFUNC(tacpad,drawText);
        [_body, [_x0 + _pad, _y + _rowH, _w - 2 * _pad, _rowH], WORD_DRAW_LEADERS_WHERE, _muted, TEXT_BODY] call EFUNC(tacpad,drawText);
    };
    [_body, [_x0 + _pad, _y, _w, _rowH], "LEADERS DRAW MEASURES. THEY SHOW ON YOUR MAP AND IN THE LIST.", _muted, TEXT_LABEL, true] call EFUNC(tacpad,drawText);
};

// the control (DESIGN_OS.md 7.2): a drop-down of the types a ROUTE can draw
// (a point, a line, an arrow, an area), its meaning the hover.
// A list host: the label on its own line, the drop-down full width under it.
private _comboRect = [_x0 + _w * 0.2, _y, _w * 0.8 - _pad, _rowH];
if (_list) then {
    [_body, [_x0 + _pad, _y, _w - 2 * _pad, _rowH], WORD_DRAW_CONTROL, _muted, TEXT_BODY, true] call EFUNC(tacpad,drawText);
    _y = _y + _rowH;
    _comboRect = [_x0 + _pad, _y, _w - 2 * _pad, _rowH];
} else {
    [_body, [_x0 + _pad, _y, _w * 0.2, _rowH], "1  CONTROL", _muted, TEXT_LABEL, true] call EFUNC(tacpad,drawText);
};
private _types = [];
{
    if (((_y getOrDefault ["shapes", []]) findIf {_x in [SHAPE_POINT, SHAPE_LINE, SHAPE_ARROW, SHAPE_AREA]}) > -1) then {
        private _name = _y getOrDefault ["displayname", _x];
        private _short = _y getOrDefault ["short", ""];
        _types pushBack [[_name, format ["%1 (%2)", _name, _short]] select (_short isNotEqualTo "" && _short isNotEqualTo _name), _x, _y getOrDefault ["meaning", ""]];
    };
} forEach ([] call EFUNC(bft,measureTypes));
_types sort true;
private _combo = (ctrlParent _body) ctrlCreate ["RscCombo", -1, _body];
_combo ctrlSetPosition _comboRect;
_combo ctrlSetFontHeight ([] call EFUNC(tacpad,fontH));
_combo ctrlCommit 0;
{
    _x params ["_label", "_id", "_meaning"];
    private _row = _combo lbAdd _label;
    _combo lbSetData [_row, _id];
    if (_meaning isNotEqualTo "") then {_combo lbSetTooltip [_row, _meaning]};
} forEach _types;
// Selected before the handler is added, so this is not taken for a pick.
_combo lbSetCurSel ((_types findIf {(_x # 1) isEqualTo GVAR(newType)}) max 0);
// A type the list does not hold takes the one the drop-down shows.
if ((_types findIf {(_x # 1) isEqualTo GVAR(newType)}) < 0 && {_types isNotEqualTo []}) then {GVAR(newType) = (_types # 0) # 1};
_combo ctrlAddEventHandler ["LBSelChanged", {
    params ["_ctrl", "_index"];
    GVAR(newType) = _ctrl lbData _index;
}];
_y = _y + _rowH + _padY;

// the shape: the map TOOLS' ROUTE
private _route = missionNamespace getVariable [QEGVAR(maptools,route), []];
if (_list) then {
    // A list host: the points drawn, then how, a line each.
    [_body, [_x0 + _pad, _y, _w - 2 * _pad, _rowH], format [WORD_DRAW_ROUTE, count _route, ["S", ""] select (count _route isEqualTo 1)],
        [_muted, _ink] select (_route isNotEqualTo []), TEXT_BODY, true] call EFUNC(tacpad,drawText);
    _y = _y + _rowH;
    [_body, [_x0 + _pad, _y, _w - 2 * _pad, _rowH], WORD_DRAW_ROUTE_HOW, _muted, TEXT_BODY] call EFUNC(tacpad,drawText);
} else {
    [_body, [_x0 + _pad, _y, _w, _rowH], format ["2  DRAW IT - map TOOLS > ROUTE: %1 POINT%2 DRAWN", count _route, ["S", ""] select (count _route isEqualTo 1)],
        [_muted, _ink] select (_route isNotEqualTo []), TEXT_LABEL, true] call EFUNC(tacpad,drawText);
};
_y = _y + _rowH + _padY;

// the name: a list host has the label, the line and SAVE each full width
private _editRect = [_x0 + _w * 0.2, _y, _w * 0.45, _rowH];
private _saveRect = [_x0 + _w * 0.68, _y, _w * 0.32 - _pad, _rowH];
if (_list) then {
    [_body, [_x0 + _pad, _y, _w - 2 * _pad, _rowH], WORD_DRAW_NAME, _muted, TEXT_BODY, true] call EFUNC(tacpad,drawText);
    _y = _y + _rowH;
    _editRect = [_x0 + _pad, _y, _w - 2 * _pad, _rowH];
    _saveRect = [_x0 + _pad, _y + _rowH + _padY, _w - 2 * _pad, _rowH];
} else {
    [_body, [_x0 + _pad, _y, _w * 0.2, _rowH], "3  NAME", _muted, TEXT_LABEL, true] call EFUNC(tacpad,drawText);
};
private _edit = (ctrlParent _body) ctrlCreate [QEGVAR(tacpad,input), -1, _body];
_edit ctrlSetPosition _editRect;
_edit ctrlSetFontHeight ([] call EFUNC(tacpad,fontH));
_edit ctrlSetText GVAR(newName);
_edit ctrlSetTextColor _ink;
_edit ctrlSetBackgroundColor _line;
_edit ctrlCommit 0;
_edit ctrlAddEventHandler ["KeyUp", {params ["_ctrl"]; GVAR(newName) = ctrlText _ctrl}];
[_body, _saveRect, ["4  SAVE", WORD_DRAW_SAVE] select _list, "fill", {
    // The first shape of the type a ROUTE of this many points can give.
    private _route = missionNamespace getVariable [QEGVAR(maptools,route), []];
    private _shapes = ([GVAR(newType)] call EFUNC(bft,measureType)) getOrDefault ["shapes", []];
    private _fits = ROUTE_SHAPES select {(_x # 0) in _shapes && {count _route >= (_x # 1)}};
    if (_fits isEqualTo []) exitWith {[NOTE_TITLE, "Draw it first: map TOOLS > ROUTE.", NOTE_WARN] call EFUNC(notify,notify)};
    private _shape = (_fits select -1) # 0;
    private _points = [_route, [_route select -1]] select (_shape isEqualTo SHAPE_POINT);
    [player, [
        ["type", GVAR(newType)],
        ["name", GVAR(newName)],
        ["shape", _shape],
        ["points", _points apply {[_x # 0, _x # 1]}]
    ]] remoteExecCall [QFUNC(srvMeasureSave), SERVER_OWNER];
    GVAR(newName) = "";
    {[APP_ID] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
}] call EFUNC(tacpad_apps,appPageButton);
