#include "script_component.hpp"
/*
 * Author: YonV
 * The EW app's INTERCEPT tab, laid out as the MCS INTERCEPT screen: every
 * signal the side hears (its ES tracks, his slice index 1) as one list.
 *
 *   chips    ALL and each band - a client-side filter (GVAR(interceptBand))
 *   header   how many signals, fixed, jammers - only what the slice knows.
 *            It carries no friend-or-foe: a track is an emitter of another
 *            side, nothing more, so none is invented.
 *   rows     FREQUENCY (FUNC(trackMhz)'s MHz), BAND, CLASS (FUNC(classShown)
 *            - ISR reads every class), ID, SIGNAL bars and LEVEL from the
 *            dBm heard, STATUS: JAMMING while his jammer sits on it
 *            (FUNC(jamHits)), FIXED, or BEARING (cuts, no fix)
 *
 * A press LOCKS a row (GVAR(locked), this screen only); a press on the locked
 * row puts the map on it (FUNC(showOnMap)), as the old ES tab's tap did. Under
 * the list, the locked track's fix or bearing, confidence and age; under that
 * the bar (FUNC(appInterceptBar)): step, release, map, what is locked, JAM.
 *
 * Also drawn by the JAMMING app (tacbft_tacpad_apps), on its own frame.
 *
 * Arguments:
 * 0: App body <CONTROL>
 * 1: Top y <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_body, 0.05] call tacbft_ew_fnc_appIntercept
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_top", 0, [0]]];

if (isNull _body) exitWith {};

private _ink = ["ink"] call EFUNC(tacpad,theme);
private _accent = ["accent"] call EFUNC(tacpad,theme);
private _accentTint = ["accentTint"] call EFUNC(tacpad,theme);
private _muted = ["muted"] call EFUNC(tacpad,theme);
private _dim = ["dim"] call EFUNC(tacpad,theme);
private _line = ["line"] call EFUNC(tacpad,theme);
private _rowH = ROW_H * EGVAR(tacpad,textScale) * EGVAR(tacpad,uiScale) * HOST_H;
(ctrlPosition _body) params ["", "", "_w", "_h"];
private _pad = PAD * HOST_W;
private _padY = PAD * HOST_H;

GVAR(mine) params ["", "_tracks", "", "", "_kit"];
private _isr = _kit param [3, false];
private _view = [] call FUNC(jamView);
private _bandsAll = BANDS_ALL;
if !(GVAR(interceptBand) in _bandsAll) then {GVAR(interceptBand) = ""};

// The list: the band filter, low frequency to high ([MHz, index] pairs - a
// tie would otherwise compare the tracks' mixed-type fields).
private _keys = [];
{
    if (GVAR(interceptBand) isEqualTo "" || {(_x select 1) isEqualTo GVAR(interceptBand)}) then {
        _keys pushBack [_x param [11, 0], _forEachIndex];
    };
} forEach _tracks;
_keys sort true;
private _shown = _keys apply {_tracks select (_x select 1)};
// A lock outlives the band filter, not the track.
private _lockedTrack = _tracks param [_tracks findIf {(_x select 0) isEqualTo GVAR(locked)}, []];
if (_lockedTrack isEqualTo []) then {GVAR(locked) = ""};
private _lockedAt = _shown findIf {(_x select 0) isEqualTo GVAR(locked)};

// --- THE CHIPS and the counts ----------------------------------------------------
private _chipW = (_w - 2 * _pad) * INTERCEPT_CHIP_W;
{
    [_body, [_pad + _forEachIndex * _chipW, _top, _chipW - _pad, _rowH], ["ALL", _x] select (_x isNotEqualTo ""), _x isEqualTo GVAR(interceptBand), {
        params ["_ctrl"];
        GVAR(interceptBand) = _ctrl getVariable [QGVAR(data), ""];
        [] call FUNC(appRedraw);
    }, _x] call FUNC(appButton);
} forEach ([""] + _bandsAll);
private _chipsEnd = _pad + (count _bandsAll + 1) * _chipW;
private _fixed = {(_x select 5) isNotEqualTo []} count _shown;
private _jams = {([_x, _isr] call FUNC(classShown)) isEqualTo CLASS_JAM} count _shown;
[_body, [_chipsEnd, _top, _w - _pad - _chipsEnd, _rowH], format ["%1 SIGNAL%2 %3 %4 FIXED %3 %5 JAMMER%6", count _shown, ["S", ""] select (count _shown == 1), MIDDOT, _fixed, _jams, ["S", ""] select (_jams == 1)], _muted, TEXT_LABEL, true, "right"] call EFUNC(tacpad,drawText);

// --- THE LIST --------------------------------------------------------------------
private _barH = _rowH * INTERCEPT_BAR_ROWS;
private _panelTop = _top + _rowH + _padY * PANEL_GAP_PADS;
private _panelH = (_h - _panelTop - _barH - _padY * (PANEL_GAP_PADS + 1)) max 0;
([_body, [_pad, _panelTop, _w - 2 * _pad, _panelH], "SIGNALS", ["ALL BANDS", GVAR(interceptBand)] select (GVAR(interceptBand) isNotEqualTo "")] call EFUNC(tacpad_apps,appPagePanel)) params ["_lx", "_ly", "_lw", "_lh"];

private _cols = INTERCEPT_COLS;
private _colX = _cols apply {_lx + _pad + (_x select 1) * (_lw - 2 * _pad)};
private _colW = [];
{
    _colW pushBack (((_colX param [_forEachIndex + 1, _lx + _lw - _pad]) - _x) - _pad);
} forEach _colX;
{
    [_body, [_colX select _forEachIndex, _ly, _colW select _forEachIndex, _rowH], _x select 0, _muted, TEXT_LABEL, true, "left", true] call EFUNC(tacpad,drawText);
} forEach _cols;
private _y = _ly + _rowH;
[_body, [_lx, _y, _lw, RULE_THIN * pixelH], _line] call EFUNC(tacpad,drawFill);

private _rowStep = _rowH * INTERCEPT_ROW_ROWS;
private _detailY = _ly + _lh - _rowH - _padY;
private _fit = floor ((_detailY - _y) / _rowStep) max 1;
if (_shown isEqualTo []) exitWith {
    [_body, [_lx + _pad, _y + _padY, _lw - 2 * _pad, _rowH], "NOTHING HEARD - NO EMITTER IN REACH OF YOUR SIDE'S SETS", _dim, TEXT_BODY] call EFUNC(tacpad,drawText);
    [_body, [_pad, _h - _barH - _padY, _w - 2 * _pad, _barH], _shown, _lockedTrack, _view] call FUNC(appInterceptBar);
};

// The locked row is always in view: the list starts as late as it must.
private _first = (_lockedAt - _fit + 1) max 0;
private _chipH = _rowH * CHIP_H_K;
private _barGap = INTERCEPT_BAR_GAP_PX * pixelW;
{
    _x params ["_id", "_band", "_dbm", "", "", "_fix", "", "", "", "_cuts", "", ["_mhz", 0]];
    private _locked = _id isEqualTo GVAR(locked);
    private _cy = _y + (_rowStep - _chipH) / 2;
    if (_locked) then {
        [_body, [_lx, _y, _lw, _rowStep], _accentTint] call EFUNC(tacpad,drawFill);
        [_body, [_lx, _y, LOCK_EDGE_PX * pixelW, _rowStep], _accent] call EFUNC(tacpad,drawFill);
    };
    private _class = [_x, _isr] call FUNC(classShown);
    private _jamming = [_view, _x] call FUNC(jamHits);
    [_body, [_colX select 0, _y, _colW select 0, _rowStep], format ["%1 MHZ", [_mhz] call FUNC(mhzText)], [_ink, _accent] select _locked, TEXT_BODY, true, "left", false, FONT_MONO] call EFUNC(tacpad,drawText);
    [_body, [_colX select 1, _cy], _chipH, _band, CHIP_OUTLINE, _colW select 1] call EFUNC(tacpad,drawChip);
    [_body, [_colX select 2, _cy], _chipH, _class, [[CHIP_OUTLINE, CHIP_DIM] select (_class isEqualTo CLASS_UNKNOWN), CHIP_ACCENT_OUTLINE] select (_class in CLASSES_HOT), _colW select 2] call EFUNC(tacpad,drawChip);
    [_body, [_colX select 3, _y, _colW select 3, _rowStep], _id, _ink, TEXT_BODY, false, "left", false, FONT_MONO] call EFUNC(tacpad,drawText);

    // SIGNAL: bars rising left to right, as many lit as the dBm reaches.
    private _frac = (((_dbm - DBM_BAR_MIN) / (DBM_BAR_MAX - DBM_BAR_MIN)) max 0) min 1;
    private _barsW = (_colW select 4) * INTERCEPT_BARS_W;
    private _oneW = (_barsW - _barGap * (INTERCEPT_BARS - 1)) / INTERCEPT_BARS;
    for "_b" from 1 to INTERCEPT_BARS do {
        private _bh = _chipH * _b / INTERCEPT_BARS;
        [_body, [(_colX select 4) + (_b - 1) * (_oneW + _barGap), _cy + _chipH - _bh, _oneW, _bh], [_line, _ink] select (_frac * INTERCEPT_BARS >= _b - 0.5)] call EFUNC(tacpad,drawFill);
    };
    [_body, [(_colX select 4) + _barsW + _pad, _y, (_colW select 4) - _barsW - _pad, _rowStep], format ["%1%2", round (_frac * PERCENT), "%"], _muted, TEXT_LABEL, false, "left", false, FONT_MONO] call EFUNC(tacpad,drawText);
    [_body, [_colX select 5, _y, _colW select 5, _rowStep], format ["%1 DBM", _dbm], _ink, TEXT_BODY, false, "left", false, FONT_MONO] call EFUNC(tacpad,drawText);

    private _status = switch (true) do {
        case (_jamming): {[STATUS_JAMMING, CHIP_ACCENT_FILL]};
        case (_fix isNotEqualTo []): {[STATUS_FIXED, CHIP_INK_FILL]};
        default {[STATUS_BEARING, CHIP_OUTLINE]};
    };
    [_body, [_colX select 6, _cy], _chipH, _status select 0, _status select 1, _colW select 6] call EFUNC(tacpad,drawChip);
    [_body, [_lx, _y + _rowStep - RULE_THIN * pixelH, _lw, RULE_THIN * pixelH], _line] call EFUNC(tacpad,drawFill);

    private _at = if (_fix isNotEqualTo []) then {_fix} else {(_cuts param [count _cuts - 1, [[0, 0]]]) select 0};
    private _hit = [_body, [_lx, _y, _lw, _rowStep], {
        params ["_ctrl"];
        (_ctrl getVariable [QGVAR(data), []]) params [["_id", ""], ["_at", []]];
        if (_id isEqualTo GVAR(locked)) exitWith {[_at] call FUNC(showOnMap)};
        GVAR(locked) = _id;
        [] call FUNC(appRedraw);
    }] call EFUNC(tacpad,drawHit);
    _hit setVariable [QGVAR(data), [_id, _at]];
    _y = _y + _rowStep;
} forEach (_shown select [_first, _fit]);

// --- THE LOCKED TRACK'S DETAIL, at the foot of the list ---------------------------
private _detail = if (GVAR(locked) isEqualTo "") then {
    format ["ROWS %1-%2 OF %3 %4 TAP A SIGNAL TO LOCK IT, TAP IT AGAIN FOR THE MAP", _first + 1, (_first + _fit) min count _shown, count _shown, MIDDOT]
} else {
    _lockedTrack params ["", "", "", "", "", "_fix", "_fixErr", "_conf", "_last", "_cuts"];
    private _where = if (_fix isNotEqualTo []) then {
        format ["FIX %1 +-%2 M", mapGridPosition _fix, _fixErr]
    } else {
        private _cut = _cuts param [count _cuts - 1, []];
        if (_cut isEqualTo []) then {"NO BEARING"} else {format ["BEARING %1 +-%2 FROM %3", _cut select 1, _cut select 2, mapGridPosition (_cut select 0)]}
    };
    format ["%1 %2 CONF %3%4 %2 HEARD %5 S AGO %2 %6 CUTS", _where, MIDDOT, round (_conf * PERCENT), "%", round (CBA_missionTime - _last), count _cuts]
};
[_body, [_lx + _pad, _detailY, _lw - 2 * _pad, _rowH], _detail, _muted, TEXT_LABEL, false, "left", false, FONT_MONO] call EFUNC(tacpad,drawText);

[_body, [_pad, _h - _barH - _padY, _w - 2 * _pad, _barH], _shown, _lockedTrack, _view] call FUNC(appInterceptBar);
