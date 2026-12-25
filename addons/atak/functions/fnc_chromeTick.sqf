#include "script_component.hpp"
/*
 * Author: YonV
 * The live parts of FUNC(chrome), written in place (tacbft_tacpad_fnc_retext):
 * CHAT's unread dot, the heading in the top bar, the battery and your
 * readout.
 *
 * THE BATTERY is the power addon's (tacbft_power_fnc_level, 0..1, -1 with
 * batteries off): hidden without it or at -1; amber when low, red only when
 * flat. Nothing here keeps a battery.
 *
 * Arguments:
 * 0: Display <DISPLAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_display] call tacbft_atak_fnc_chromeTick
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]]];

if (isNull _display) exitWith {};
private _live = _display getVariable [QGVAR(live), createHashMap];
private _unit = call CBA_fnc_currentUnit;
if (isNull _unit) exitWith {};
// The top bar's ink (FUNC(chrome)): brighter on a night scheme.
private _ink = _live getOrDefault ["barInk", ["ink"] call EFUNC(tacpad,theme)];

(_live getOrDefault ["badge", controlNull]) ctrlShow (([] call FUNC(unread)) > 0);

private _heading = (round getDir _unit) mod DEGREES;
private _hdgText = [_heading, HEADING_DIGITS] call CBA_fnc_formatNumber;
// The heading in the top bar (user, 2026-12-24: "put the degrees on the top
// menu bar of all devices"), written only when it changed.
private _hdgCtrl = _live getOrDefault ["heading", controlNull];
if (!isNull _hdgCtrl && {(_hdgCtrl getVariable [QGVAR(heading), ""]) isNotEqualTo _hdgText}) then {
    _hdgCtrl setVariable [QGVAR(heading), _hdgText];
    [_hdgCtrl, format [TOP_HDG, _hdgText], _ink, TEXT_BODY, true, "left", false, ""] call EFUNC(tacpad,retext);
};

// THE BMS HANDHELD'S STATUS BAR (FUNC(chrome)): the walking view's cells, icon
// and value centred in each, drawn again only when they changed.
(_live getOrDefault ["status", []]) params [["_statusCells", []], ["_statusWas", ""]];
if (_statusCells isNotEqualTo [] && {!isNil QEFUNC(devices,overlayStatus)}) then {
    private _status = [] call EFUNC(devices,overlayStatus);
    if (str _status isEqualTo _statusWas) exitWith {};
    _live set ["status", [_statusCells, str _status]];
    private _lineH = [TEXT_BODY] call EFUNC(tacpad,textH);
    private _fontH = [] call EFUNC(tacpad,fontH);
    {
        _x params ["_icon", "_text", "_rect"];
        _rect params ["_cx", "_cy", "_cw", "_ch"];
        private _cell = _status param [_forEachIndex, []];
        if (_cell isEqualTo []) then {
            _icon ctrlShow false;
            _text ctrlShow false;
            continue;
        };
        _cell params [["_word", "", [""]], ["_value", "", [""]], ["_state", 1, [0]], ["_texture", "", [""]]];
        private _colour = [(_ink select [0, 3]) + [BMS_STATUS_DIM_ALPHA], _ink, BATT_AMBER, BATT_RED] select (_state max 0 min 3);
        private _hasIcon = _texture isNotEqualTo "";
        private _words = [format ["%1 %2", _word, _value], _value] select _hasIcon;
        private _iconH = _lineH * BMS_STATUS_ICON_K;
        private _iconW = [0, _iconH * pixelW / pixelH * (1 + BMS_STATUS_GAP_K)] select _hasIcon;
        private _textW = (_words getTextWidth [FONT_LABEL, _fontH]) min (_cw - _iconW);
        private _left = _cx + (_cw - _iconW - _textW) / 2;
        // The battery, the last cell, at the bar's right end (user, 2026-12-24:
        // "Shove the battery all the way to the right").
        if (_forEachIndex isEqualTo (count _statusCells - 1)) then {_left = _cx + _cw - _iconW - _textW};
        _icon ctrlSetPosition [_left, _cy + (_ch - _iconH) / 2, _iconH * pixelW / pixelH, _iconH];
        _icon ctrlSetText _texture;
        _icon ctrlSetTextColor _colour;
        _icon ctrlCommit 0;
        _icon ctrlShow _hasIcon;
        _text ctrlSetPosition [_left + _iconW, _cy + (_ch - _lineH) / 2, _cw - (_left + _iconW - _cx), _lineH];
        _text ctrlCommit 0;
        [_text, _words, _colour, TEXT_BODY, false, "left", false, ""] call EFUNC(tacpad,retext);
        _text ctrlShow true;
    } forEach _statusCells;
};

(_live getOrDefault ["battery", []]) params [["_battIcon", controlNull], ["_battText", controlNull]];
private _level = -1;
if (!isNil QEFUNC(power,level)) then {_level = [] call OPTFUNC(power,level)};
if (isNil "_level" || {!(_level isEqualType 0)}) then {_level = -1};
private _hasBattery = _level >= 0;
_battIcon ctrlShow _hasBattery;
_battText ctrlShow _hasBattery;
if (_hasBattery) then {
    private _colour = switch (true) do {
        case (_level <= BATT_FLAT): {BATT_RED};
        case (_level < BATT_LOW): {BATT_AMBER};
        default {_ink};
    };
    _battIcon ctrlSetTextColor _colour;
    _battIcon ctrlSetText ([_level] call EFUNC(devices,battIcon));
    [_battText, format [BATT_FORMAT, round (_level * PERCENT), "%"], _colour, TEXT_BODY, true, "left", false, ""] call EFUNC(tacpad,retext);
};

// THE PANE AND THE MENU GO OVER THEM (owner, 2026-12-24: "the radio chips
// and the where I am are over the menu"; "the where I am seems to be over the
// map tool"): the chip and the readout are down while a pane or an app is open.
private _clear = GVAR(panel) isEqualTo "" && {(uiNamespace getVariable [QEGVAR(tacpad,appCurrent), ""]) isEqualTo ""};

// The radio chip: the net you are on, drawn again only when it changed.
(_live getOrDefault ["nets", []]) params [["_nets", controlNull], ["_netKeys", createHashMap]];
if (!isNull _nets) then {
    _nets ctrlShow _clear;
    if (_clear) then {[_nets, _netKeys, true, _live getOrDefault ["textH", -1]] call EFUNC(devices,tabletNets)};
};

private _readout = _live getOrDefault ["readout", []];
(_live getOrDefault ["readoutBox", controlNull]) ctrlShow _clear;
{_x ctrlShow _clear} forEach _readout;
if (_readout isNotEqualTo [] && _clear) then {
    private _words = [
        format [READOUT_GRID, [] call EFUNC(devices,overlayGrid)],
        format [READOUT_ALT, round ((getPosASL _unit) # 2)],
        format [READOUT_SPD, round speed (vehicle _unit)]
    ];
    {
        [_x, _words param [_forEachIndex, ""], _ink, TEXT_BODY, true, "left", false, ""] call EFUNC(tacpad,retext);
    } forEach _readout;
};
