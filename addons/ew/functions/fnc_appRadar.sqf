#include "script_component.hpp"
/*
 * Author: YonV
 * The EW app's RADAR tab: the Military Container Systems air picture, laid
 * out as its RADAR screen, from the MCS compat (tacbft_compat_mcs_fnc_picture -
 * the masts of his side's network and every drone a mast on the air sees):
 *
 *   AIR PICTURE  the scope (FUNC(appRadarScope))
 *   TRACKS       each drone: number, friend-or-foe (MCS's own), range,
 *                altitude, speed, and a tag - HOSTILE / FRIEND / UNKNOWN,
 *                JAMMED (soft kill) or KILLED (hard kill). A press picks it.
 *   the card     the picked track: RANGE, BEARING, ALTITUDE, SPEED, HEADING,
 *                FREQ MHZ (tacbft_tacpad_apps_fnc_kvRow), and its jam state
 *   MASTS        name, ONLINE / STOWED, range
 *
 * Without the compat (MCS not loaded) it says so in one line. Redrawn when the
 * stepped picture changes (FUNC(radarKey), in FUNC(appSeen)).
 *
 * Arguments:
 * 0: App body <CONTROL>
 * 1: Top y <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_body, 0.05] call tacbft_ew_fnc_appRadar
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_top", 0, [0]]];

if (isNull _body) exitWith {};

private _ink = ["ink"] call EFUNC(tacpad,theme);
private _accent = ["accent"] call EFUNC(tacpad,theme);
private _accentText = ["accentText"] call EFUNC(tacpad,theme);
private _accentTint = ["accentTint"] call EFUNC(tacpad,theme);
private _muted = ["muted"] call EFUNC(tacpad,theme);
private _dim = ["dim"] call EFUNC(tacpad,theme);
private _line = ["line"] call EFUNC(tacpad,theme);
private _green = ["swatchGreen"] call EFUNC(tacpad,theme);
private _yellow = ["swatchYellow"] call EFUNC(tacpad,theme);
private _rowH = ROW_H * EGVAR(tacpad,textScale) * EGVAR(tacpad,uiScale) * HOST_H;
(ctrlPosition _body) params ["", "", "_w", "_h"];
private _pad = PAD * HOST_W;
private _padY = PAD * HOST_H;

if (isNil QEFUNC(compat_mcs,picture)) exitWith {
    [_body, [_pad, _top, _w - 2 * _pad, _rowH], "MCS IS NOT LOADED - NO AIR PICTURE (MILITARY CONTAINER SYSTEMS MASTS FEED THIS TAB)", _muted, TEXT_BODY, true] call EFUNC(tacpad,drawText);
};

([] call EFUNC(compat_mcs,picture)) params ["", ["_masts", []], ["_tracks", []]];
if ((_tracks findIf {(_x select 0) isEqualTo GVAR(radarPick)}) < 0) then {
    GVAR(radarPick) = (_tracks param [0, [objNull]]) select 0;
};
private _pick = GVAR(radarPick);
private _online = {_x select 1} count _masts;

private _fnc_name = {
    params ["_n"];
    format ["T%1", [_n, RADAR_TRACK_DIGITS] call CBA_fnc_formatNumber]
};
private _fnc_iff = {
    params ["_iff"];
    switch (_iff) do {
        case MCS_IFF_FRIEND: {["FRIEND", _green, CHIP_OUTLINE]};
        case MCS_IFF_HOSTILE: {["HOSTILE", _accent, CHIP_ACCENT_OUTLINE]};
        default {["UNKNOWN", _yellow, CHIP_DIM]};
    }
};
private _fnc_km = {
    params ["_m"];
    if (_m >= M_PER_KM) then {format ["%1 KM", (_m / M_PER_KM) toFixed KM_DECIMALS]} else {format ["%1 M", round _m]}
};

// --- THE SCOPE, left ---------------------------------------------------------------
private _panelH = _h - _top - _padY;
private _scopeW = (_w - 2 * _pad) * RADAR_SCOPE_W;
private _scope = [_body, [_pad, _top, _scopeW, _panelH], "AIR PICTURE",
    format ["%1 MAST%2 ONLINE %3 %4 TRACK%5", _online, ["S", ""] select (_online == 1), MIDDOT, count _tracks, ["S", ""] select (count _tracks == 1)]] call EFUNC(tacpad_apps,appPagePanel);
[_body, _scope, _tracks, _masts, _pick] call FUNC(appRadarScope);

// --- TRACKS, right -----------------------------------------------------------------
private _rx = _pad + _scopeW + _pad * PANEL_GAP_PADS;
private _rw = _w - _pad - _rx;
private _tracksH = _panelH * RADAR_TRACKS_SHARE;
private _cardH = _panelH * RADAR_CARD_SHARE;
private _hostile = {(_x select 1) isEqualTo MCS_IFF_HOSTILE} count _tracks;
([_body, [_rx, _top, _rw, _tracksH - _padY], "TRACKS", format ["%1 %2 %3 HOSTILE", count _tracks, MIDDOT, _hostile]] call EFUNC(tacpad_apps,appPagePanel)) params ["_tx", "_ty", "_tw", "_th"];
private _rowStep = _rowH * RADAR_TRACK_ROWS;
private _chipH = _rowH * CHIP_H_K;
private _atY = _ty;
if (_tracks isEqualTo []) then {
    [_body, [_tx + _pad, _atY + _padY, _tw - 2 * _pad, _rowH], "NO DRONE IN THE AIR A MAST ON THE AIR SEES", _dim, TEXT_LABEL] call EFUNC(tacpad,drawText);
};
{
    if (_atY + _rowStep > _ty + _th) exitWith {};
    _x params ["_d", "_iff", "_jam", "", "", "_n"];
    ([_iff] call _fnc_iff) params ["_word", "_colour", "_style"];
    if (_d isEqualTo _pick) then {
        [_body, [_tx, _atY, _tw, _rowStep], _accentTint] call EFUNC(tacpad,drawFill);
        [_body, [_tx, _atY, LOCK_EDGE_PX * pixelW, _rowStep], _accent] call EFUNC(tacpad,drawFill);
    };
    private _tag = switch (_jam) do {
        case MCS_JAM_SOFT: {["JAMMED", CHIP_ACCENT_FILL]};
        case MCS_JAM_HARD: {["KILLED", CHIP_INK_FILL]};
        default {[_word, _style]};
    };
    private _sw = _rowH * pixelW / pixelH * CHIP_H_K;
    [_body, [_tx + _pad * 2, _atY + (_rowStep - _chipH) / 2, _sw, _chipH], _colour] call EFUNC(tacpad,drawFill);
    private _textX = _tx + _pad * 3 + _sw;
    private _name = if (_iff isEqualTo MCS_IFF_FRIEND) then {toUpper getText (configOf _d >> "displayName")} else {_word};
    [_body, [_textX, _atY, _tw * RADAR_TRACK_TEXT_W, _rowH], format ["%1  %2", [_n] call _fnc_name, _name], _ink, TEXT_BODY, true, "left", false, FONT_MONO] call EFUNC(tacpad,drawText);
    [_body, [_textX, _atY + _rowH * (RADAR_TRACK_ROWS - 1), _tw * RADAR_TRACK_TEXT_W, _rowH], format ["%1 %2 %3 M %2 %4 KM/H", [player distance2D _d] call _fnc_km, MIDDOT, round ((ASLToAGL getPosASL _d) select 2), round speed _d], _muted, TEXT_LABEL, false, "left", false, FONT_MONO] call EFUNC(tacpad,drawText);
    private _tagW = [_tag select 0] call EFUNC(tacpad,chipWidth);
    [_body, [_tx + _tw - _pad * 2 - _tagW, _atY + (_rowStep - _chipH) / 2], _chipH, _tag select 0, _tag select 1] call EFUNC(tacpad,drawChip);
    [_body, [_tx, _atY + _rowStep - RULE_THIN * pixelH, _tw, RULE_THIN * pixelH], _line] call EFUNC(tacpad,drawFill);
    private _hit = [_body, [_tx, _atY, _tw, _rowStep], {
        params ["_ctrl"];
        GVAR(radarPick) = _ctrl getVariable [QGVAR(data), objNull];
        [] call FUNC(appRedraw);
    }] call EFUNC(tacpad,drawHit);
    _hit setVariable [QGVAR(data), _d];
    _atY = _atY + _rowStep;
} forEach _tracks;

// --- THE PICKED TRACK'S CARD ---------------------------------------------------------
private _cardTop = _top + _tracksH;
private _sel = _tracks param [_tracks findIf {(_x select 0) isEqualTo _pick}, []];
private _cardTitle = if (_sel isEqualTo []) then {"TRACK"} else {
    format ["%1 %2 %3", [_sel select 5] call _fnc_name, MIDDOT, ([_sel select 1] call _fnc_iff) select 0]
};
([_body, [_rx, _cardTop, _rw, _cardH - _padY], _cardTitle] call EFUNC(tacpad_apps,appPagePanel)) params ["_kx", "_ky", "_kw", "_kh"];
if (_sel isEqualTo []) then {
    [_body, [_kx + _pad, _ky + _padY, _kw - 2 * _pad, _rowH], "PICK A TRACK", _dim, TEXT_LABEL] call EFUNC(tacpad,drawText);
} else {
    _sel params ["_d", "_iff", "_jam", "_mast", "_mhz"];
    private _colour = ([_iff] call _fnc_iff) select 1;
    private _mastName = (_masts param [_masts findIf {(_x select 0) isEqualTo _mast}, []]) param [3, ""];
    private _sub = ["UAV", ["FIXED WING", "ROTARY WING"] select (_d isKindOf "Helicopter"), _mastName] select {_x isNotEqualTo ""};
    [_body, [_kx + _pad, _ky, _kw - 2 * _pad, _rowH], _sub joinString format [" %1 ", MIDDOT], _muted, TEXT_LABEL, true] call EFUNC(tacpad,drawText);
    private _kvH = [_body, [_kx + _pad, _ky + _rowH, _kw - 2 * _pad], [
        ["RANGE", [player distance2D _d] call _fnc_km, _colour],
        ["BEARING", format ["%1%2", [round (player getDir _d), AZIMUTH_DIGITS] call CBA_fnc_formatNumber, DEGREE_SIGN], _colour],
        ["ALTITUDE", format ["%1 M", round ((ASLToAGL getPosASL _d) select 2)]],
        ["SPEED", format ["%1 KM/H", round speed _d]],
        ["HEADING", format ["%1%2", [round getDir _d, AZIMUTH_DIGITS] call CBA_fnc_formatNumber, DEGREE_SIGN]],
        ["FREQ MHZ", [_mhz] call FUNC(mhzText)]
    ], 2] call EFUNC(tacpad_apps,kvRow);
    private _barY = (_ky + _rowH + _kvH + _padY) min (_ky + _kh - _rowH * CELL_ROWS - _padY);
    private _bar = [_kx + _pad, _barY, _kw - 2 * _pad, _rowH * CELL_ROWS];
    private _barText = switch (_jam) do {
        case MCS_JAM_SOFT: {format ["JAMMED %1 %2 MHZ %1 LINK DISRUPTED", MIDDOT, [_mhz] call FUNC(mhzText)]};
        case MCS_JAM_HARD: {"KILLED - ELECTRONICS DEAD"};
        default {format ["LINK FREE %1 %2 MHZ", MIDDOT, [_mhz] call FUNC(mhzText)]};
    };
    if (_jam in [MCS_JAM_SOFT, MCS_JAM_HARD]) then {
        [_body, _bar, _accent] call EFUNC(tacpad,drawFill);
        [_body, _bar, _barText, ["ground"] call EFUNC(tacpad,theme), TEXT_BODY, true, "center", false, FONT_MONO] call EFUNC(tacpad,drawText);
    } else {
        [_body, _bar, _line, RULE_THIN] call EFUNC(tacpad,drawFrame);
        [_body, _bar, _barText, _ink, TEXT_BODY, true, "center", false, FONT_MONO] call EFUNC(tacpad,drawText);
    };
};

// --- MASTS ----------------------------------------------------------------------------
private _mastTop = _cardTop + _cardH;
([_body, [_rx, _mastTop, _rw, (_top + _panelH - _mastTop) max 0], "MASTS",
    format ["%1 IN NETWORK %2 %3 ONLINE", count _masts, MIDDOT, _online]] call EFUNC(tacpad_apps,appPagePanel)) params ["_mx", "_my", "_mw", "_mh"];
_atY = _my;
if (_masts isEqualTo []) then {
    [_body, [_mx + _pad, _atY + _padY, _mw - 2 * _pad, _rowH], "NO MAST IN YOUR SIDE'S NETWORK", _dim, TEXT_LABEL] call EFUNC(tacpad,drawText);
};
{
    if (_atY + _rowH > _my + _mh) exitWith {};
    _x params ["", "_on", "_mRange", "_name"];
    private _dotW = RADAR_MAST_PX * pixelW;
    private _dotH = RADAR_MAST_PX * pixelH;
    [_body, [_mx + _pad * 2, _atY + (_rowH - _dotH) / 2, _dotW, _dotH], [_dim, _ink] select _on] call EFUNC(tacpad,drawFill);
    [_body, [_mx + _pad * 3 + _dotW, _atY, _mw / 2, _rowH], _name, [_muted, _ink] select _on, TEXT_BODY, true, "left", false, FONT_MONO] call EFUNC(tacpad,drawText);
    [_body, [_mx + _mw / 2, _atY, _mw / 2 - _pad * 2, _rowH], format ["%1 %2 %3", ["STOWED", "ONLINE"] select _on, MIDDOT, [_mRange] call _fnc_km], [_muted, _accentText] select _on, TEXT_LABEL, true, "right", false, FONT_MONO] call EFUNC(tacpad,drawText);
    _atY = _atY + _rowH;
} forEach _masts;
