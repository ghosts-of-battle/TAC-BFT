#include "script_component.hpp"
/*
 * Author: YonV
 * CONTROL's strip under the two panels (FUNC(appControl)) - what the old EA
 * tab carried besides the jammer itself, kept compact:
 *
 *   DECOYS        how many he has out, the profile to copy and PLACE DECOY
 *                 (FUNC(decoyPlace)); ISR only
 *   JAMMED HERE   radio, data and GPS jammed where he stands, from the
 *                 scanner (tacbft_hacking_fnc_scannerRead), when he has one
 *   NETWORK       the side's jammers: how many, how many on the air, and the
 *                 others by device id
 *
 * Arguments:
 * 0: App body <CONTROL>
 * 1: The strip's rectangle [x, y, w, h] <ARRAY>
 * 2: His jammer (FUNC(jamView)) <HASHMAP>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_body, _rect, _view] call tacbft_ew_fnc_appControlStrip
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_rect", [0, 0, 0, 0], [[]], 4], ["_view", createHashMap, [createHashMap]]];

_rect params ["_x0", "_y0", "_w"];

private _ink = ["ink"] call EFUNC(tacpad,theme);
private _accent = ["accent"] call EFUNC(tacpad,theme);
private _muted = ["muted"] call EFUNC(tacpad,theme);
private _dim = ["dim"] call EFUNC(tacpad,theme);
private _line = ["line"] call EFUNC(tacpad,theme);
private _rowH = ROW_H * EGVAR(tacpad,textScale) * EGVAR(tacpad,uiScale) * HOST_H;
private _pad = PAD * HOST_W;
private _padY = PAD * HOST_H;

GVAR(mine) params ["", "", "", "", "", "", "", "", ["_decoys", 0], ["_sideJams", []]];
private _isr = _view get "isr";
private _has = _view get "hasJammer";
private _devId = _view get "devId";

[_body, [_x0, _y0, _w, RULE_THIN * pixelH], _line] call EFUNC(tacpad,drawFill);
private _y = _y0 + _padY;

// --- DECOYS, left -----------------------------------------------------------------
private _decoyW = _w * CONTROL_DECOY_W;
private _labelW = _decoyW * CONTROL_LABEL_W;
[_body, [_x0, _y, _labelW, _rowH], format ["DECOYS %1 / %2", _decoys, DECOYS_PER_MAN], _muted, TEXT_LABEL, true] call EFUNC(tacpad,drawText);
if (_isr) then {
    private _profiles = DECOY_PROFILES;
    private _cells = (_profiles apply {[toUpper _x, _x isEqualTo GVAR(decoyProfile), _x, true]});
    private _cellsW = _decoyW - _labelW - _pad;
    private _placeW = _cellsW / (count _profiles + 1);
    [_body, [_x0 + _labelW, _y, _cellsW - _placeW, _rowH], _cells, {
        params ["_ctrl"];
        GVAR(decoyProfile) = _ctrl getVariable [QGVAR(data), "handheld"];
        [] call FUNC(appRedraw);
    }] call FUNC(appSegments);
    [_body, [_x0 + _labelW + _cellsW - _placeW + _pad, _y, _placeW - _pad, _rowH], "PLACE", false, {
        [player, GVAR(decoyProfile), ""] call FUNC(decoyPlace);
    }, "", _decoys < DECOYS_PER_MAN] call FUNC(appButton);
} else {
    [_body, [_x0 + _labelW, _y, _decoyW - _labelW, _rowH], "DECOYS ARE FOR ISR OPERATORS", _dim, TEXT_LABEL] call EFUNC(tacpad,drawText);
};

// --- JAMMED HERE, right: what is being done to HIM, from the scanner --------------
private _hx = _x0 + _decoyW + _pad * PANEL_GAP_PADS;
private _hw = _x0 + _w - _hx;
if (!isNil QEFUNC(hacking,scannerRead) && {[player] call EFUNC(hacking,hasScanner)}) then {
    ([] call EFUNC(hacking,scannerRead)) params ["", "", "", ["_all", 0], "", "", "", "", ["_jr", 0], ["_jd", 0], ["_jg", 0]];
    if (_jr + _jd + _jg <= 0 && _all > 0) then {_jr = _all};
    private _hl = _hw * CONTROL_LABEL_W;
    [_body, [_hx, _y, _hl, _rowH], "JAMMED HERE", _muted, TEXT_LABEL, true, "left", true] call EFUNC(tacpad,drawText);
    private _cellW = (_hw - _hl) / 3;
    {
        _x params ["_name", "_f"];
        private _p = round (_f * PERCENT);
        [_body, [_hx + _hl + _forEachIndex * _cellW, _y, _cellW, _rowH], format ["%1 %2%3", _name, _p, "%"], [_ink, _accent] select (_p > 0), TEXT_BODY, true, "left", false, FONT_MONO] call EFUNC(tacpad,drawText);
    } forEach [["RADIO", _jr], ["DATA", _jd], ["GPS", _jg]];
};
_y = _y + _rowH + _padY;

// --- NETWORK: the side's jammers, the others by device id -------------------------
if (_sideJams isEqualTo []) exitWith {};
private _onCount = {_x param [2, false]} count _sideJams;
private _others = _sideJams select {(_x param [3, ""]) isNotEqualTo _devId || !_has};
private _named = (_others select [0, NETWORK_SHOWN]) apply {
    _x params ["", ["_m", ""], ["_o", false], ["_id", ""]];
    format ["%1 %2 %3", _id, toUpper _m, ["STBY", "ON AIR"] select _o]
};
[_body, [_x0, _y, _w, _rowH], format ["NETWORK %1 %2 ON THE SIDE, %3 ON AIR%4", MIDDOT, count _sideJams, _onCount,
    [format [" %1 %2", MIDDOT, _named joinString " / "], ""] select (_named isEqualTo [])], _muted, TEXT_LABEL, true] call EFUNC(tacpad,drawText);
