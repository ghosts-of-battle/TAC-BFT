#include "script_component.hpp"
/*
 * Author: YonV
 * Lays one label beside each key printed on the frame
 * (docs/new/DESIGN_OS.md section 5), hidden until FUNC(hintDraw) fills it. Where
 * each key is and which edge it is on come from CfgTacbftDevices keys[]. A new
 * placement replaces the old labels.
 *
 * - THE TABLETS: in the strip on the key edge (FUNC(tabletRows)), centred by its
 *   key. A press on a label is a press on its
 *   key. Keys 5-8 that a frame does not print (the UAV tablet, the RDC) get
 *   theirs under the printed ones, so every app key can be pressed. A key on the
 *   other edge (the vehicle frame's arrows) has no label: its print says it.
 * - THE SMALL DEVICES: in the screen beside the key, one line.
 * - EVERY FRAME'S ARROWS: the key each is bound to, on the frame under the
 *   arrow, in the bezel the old printed words were taken off
 *   (tools/gen_devices.py blank_words; user, 2026-12-24: "I wanted text on
 *   the frame"); FUNC(hintDraw) writes them.
 *
 * Arguments:
 * 0: The device's display (the tablet dialog or a walking-view layer) <DISPLAY>
 * 1: Frame class in CfgTacbftDevices <STRING>
 * 2: Frame position [x, y, w, h] <ARRAY>
 * 3: Screen position [x, y, w, h] <ARRAY>
 *
 * Return Value:
 * Number of labels laid <NUMBER>
 *
 * Example:
 * [_display, "large", _framePos, _screenPos] call tacbft_devices_fnc_hintPlace
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]], ["_frame", "", [""]], ["_framePos", [], [[]], 4], ["_screenPos", [], [[]], 4]];
if (isNull _display) exitWith {0};

{
    {ctrlDelete _x} forEach [_y select 0, _y select 2, _y select 3, _y param [6, controlNull]];
} forEach (_display getVariable [QGVAR(hintCtrls), createHashMap]);
{ctrlDelete (_x select 1)} forEach (_display getVariable [QGVAR(keyLegends), []]);
private _ctrls = createHashMap;
_display setVariable [QGVAR(hintCtrls), _ctrls];
_display setVariable [QGVAR(hintShown), []];

private _class = [_frame] call FUNC(deviceClass);
((createHashMapFromArray HINT_DESIGN) getOrDefault [_class, [TABLET_DESIGN_W, TABLET_DESIGN_H]]) params ["_designW", "_designH"];
_framePos params ["_fx", "_fy", "_fw", "_fh"];
_screenPos params ["_sx", "_sy", "_sw", "_sh"];
private _unitW = _sw / _designW;
private _unitH = _sh / _designH;
// The one text size, and the strip's lines of it.
private _textH = [_class isEqualTo DEVICE_CLASS_FULL] call EFUNC(tacpad,fontH);
private _h = _textH * TEXT_LEADING;
private _linesH = MAP_FIRST_HINT_LINES * _h;
private _w = ((createHashMapFromArray HINT_W_U) getOrDefault [_class, HINT_W_DEFAULT_U]) * _unitW;
private _insetX = HINT_INSET_U * _unitW;
private _insetY = HINT_INSET_U * _unitH;
private _aligns = createHashMapFromArray HINT_ALIGN;
((_display getVariable [QGVAR(rows), createHashMap]) getOrDefault ["hints", [0, 0, 0, 0]]) params ["_tx", "_ty", "_tw", "_th"];
private _hasStrip = (_display getVariable [QGVAR(mapFirst), false]) && _tw > 0 && _th > 0;
private _keys = getArray (configFile >> "CfgTacbftDevices" >> _frame >> "keys");

// --- the strip's cells: [key, centre along the strip] --------------------------
private _stripKeys = [];
private _along = false;
if (_hasStrip) then {
    _along = (_keys findIf {(_x # 1) isEqualTo "bottom"}) >= 0;
    {
        _x params ["_name", "_edge", "_kx", "_ky", "_kw", "_kh"];
        if (_edge isEqualTo "left" || _name isEqualTo KEY_POWER) then {continue};
        _stripKeys pushBack [_name, [_fy + (_ky + _kh / 2) * _fh, _fx + (_kx + _kw / 2) * _fw] select _along];
    } forEach _keys;
    // Keys 5-8 the frame does not print, under its last one.
    private _printed = _stripKeys apply {_x # 0};
    private _extra = HINT_APP_KEYS select {!(_x in _printed)};
    private _at = selectMax (_stripKeys apply {_x # 1});
    private _pitch = ((_ty + _th - _at) / (count _extra + 1)) min _linesH;
    {
        _stripKeys pushBack [_x, _at + (_forEachIndex + 1) * _pitch];
    } forEach _extra;
};
private _centres = _stripKeys apply {_x # 1};
private _from = [_ty, _tx] select _along;
private _to = _from + ([_th, _tw] select _along);
{
    _x params ["_name", "_centre"];
    // As tall (or wide) as the room to the nearest neighbour, at most the lines.
    private _room = selectMin ((_centres apply {abs (_x - _centre)}) select {_x > 0});
    if (isNil "_room") then {_room = _to - _from};
    private _cell = if (_along) then {
        [_centre - _room / 2, _ty, _room, _th]
    } else {
        private _high = _room min _linesH;
        [_tx, (_centre - _high / 2) max _ty min (_ty + _th - _high), _tw, _high]
    };
    _cell params ["_cx", "_cy", "_cw", "_ch"];
    private _padW = MAP_FIRST_HINT_PAD_U * _unitW;
    private _back = _display ctrlCreate ["RscText", -1];
    _back ctrlSetPosition [_cx, _cy + _insetY / 2, _cw, _ch - _insetY];
    _back ctrlShow false;
    _back ctrlCommit 0;
    private _ctrl = _display ctrlCreate ["RscStructuredText", -1];
    _ctrl ctrlSetBackgroundColor [0, 0, 0, 0];
    _ctrl ctrlShow false;
    _ctrl ctrlCommit 0;
    // The key's icon as a picture (FUNC(hintDraw)), centred on the key.
    private _pic = _display ctrlCreate ["RscPictureKeepAspect", -1];
    _pic ctrlShow false;
    _pic ctrlCommit 0;
    private _button = _display ctrlCreate [QGVAR(keyButton), -1];
    _button ctrlSetPosition _cell;
    _button ctrlShow false;
    _button ctrlCommit 0;
    _button setVariable [QGVAR(keyIndex), (createHashMapFromArray KEY_NAME_INDEX) getOrDefault [_name, -1]];
    _button ctrlAddEventHandler ["ButtonClick", {[(_this # 0) getVariable [QGVAR(keyIndex), -1]] call FUNC(softKey)}];
    _ctrls set [_name, [_ctrl, "center", _back, _button,
        [_cx + _padW, _cy + _insetY / 2, _cw - 2 * _padW, _ch - _insetY], _textH, _pic]];
} forEach _stripKeys;

// --- the labels in the screen ---------------------------------------------------
{
    _x params [["_name", "", [""]], ["_edge", "", [""]], ["_kx", 0, [0]], ["_ky", 0, [0]], ["_kw", 0, [0]], ["_kh", 0, [0]]];
    if (_name in ["", KEY_POWER] || _name in _ctrls) then {continue};
    // NOT ON A TABLET WITH A STRIP: the keys on the other edge (the vehicle
    // frame's printed arrows) had a label on the map beside them, small grey
    // boxes at the map's left edge (user, 2026-12-24: "little gray boxes on the
    // left side ... Why haven't you removed them yet?"); their bound keys are
    // on the frame (below).
    if (_hasStrip) then {continue};
    // NO WORDS BY THE ARROWS (user, 2026-12-24: "You don't need to label it ...
    // I only wanted the keybinds next to the arrows"): their bound keys are on
    // the frame (below).
    if (_name in HINT_ARROW_KEYS) then {continue};
    private _keyY = _ky + _kh / 2;
    private _labelH = _h;
    private _centreX = _fx + (_kx + _kw / 2) * _fw;
    private _labelY = (_fy + _keyY * _fh - _labelH / 2) max _sy min (_sy + _sh - _labelH);
    private _pos = switch (_edge) do {
        case "left": {[_sx + _insetX, _labelY, _w, _labelH]};
        case "bottom": {
            private _bw = _kw * _fw * HINT_BOTTOM_K;
            [(_centreX - _bw / 2) max _sx min (_sx + _sw - _bw), _sy + _sh - _labelH - _insetY, _bw, _labelH]
        };
        default {[_sx + _sw - _w - _insetX, _labelY, _w, _labelH]};
    };
    private _ctrl = _display ctrlCreate ["RscStructuredText", -1];
    _ctrl ctrlSetPosition _pos;
    _ctrl ctrlSetFontHeight _textH;
    _ctrl ctrlSetBackgroundColor COLOUR_BAR_SCRIM;
    _ctrl ctrlShow false;
    _ctrl ctrlCommit 0;
    _ctrls set [_name, [_ctrl, _aligns getOrDefault [_edge, "right"], controlNull, controlNull, _pos, _textH]];
} forEach _keys;

// --- the arrows' bound keys on the frame -----------------------------------------
// From the key cap's foot to the next key's cap in the same column (the last:
// a share of a key down), as wide as KEY_LEGEND_W_K keys, centred on it.
private _legends = [];
{
    _x params [["_name", "", [""]], "", ["_kx", 0, [0]], ["_ky", 0, [0]], ["_kw", 0, [0]], ["_kh", 0, [0]]];
    if !(_name in HINT_ARROW_KEYS) then {continue};
    private _foot = _ky + _kh;
    private _next = selectMin ((_keys select {(_x # 3) >= _foot - KEY_LEGEND_IN_K * _kh && {abs ((_x # 2) - _kx) < _kw / 2}} apply {_x # 3}) + [_foot + KEY_LEGEND_LAST_K * _kh]);
    private _top = _fy + (_foot - KEY_LEGEND_IN_K * _kh) * _fh;
    private _bandH = (_next + KEY_LEGEND_IN_K * _kh) * _fh + _fy - _top;
    private _bandW = _kw * KEY_LEGEND_W_K * _fw;
    private _ctrl = _display ctrlCreate ["RscStructuredText", -1];
    _ctrl ctrlSetBackgroundColor [0, 0, 0, 0];
    private _legendH = _textH min (_bandH * KEY_LEGEND_FIT_K);
    _ctrl ctrlSetPosition [_fx + (_kx + _kw / 2) * _fw - _bandW / 2, _top + (_bandH - _legendH * TEXT_LEADING) / 2, _bandW, _legendH * TEXT_LEADING];
    _ctrl ctrlSetFontHeight _legendH;
    _ctrl ctrlCommit 0;
    _legends pushBack [_name, _ctrl, _bandW, _legendH];
} forEach _keys;
_display setVariable [QGVAR(keyLegends), _legends];

count _ctrls
