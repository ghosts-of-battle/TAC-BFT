#include "script_component.hpp"
/*
 * Author: YonV
 * The phone's and the side devices' net band with TFAR or ACRE: one row per
 * radio carried (user, 2026-12-20: "a second chip row if there is a second
 * radio, 3rd if 3 radios ... need to say what the radio is in a short form";
 * FUNC(netChannels)). The row starts with the radio's short name, then
 * RADIO_OVERLAY_CHIPS chips of the page shown, by name. NO PAGE MARKER (user,
 * 2026-12-24: "There is no sense putting anything on here that's not usable or
 * readable" - no key turns the pages): the chips take the room. The band is a
 * row high per radio (FUNC(overlayRows)).
 *
 * Uses net cells 0-8 (OVERLAY_RADIO_CELLS) and the radio name controls; with no
 * rows it hides what only it uses, and FUNC(overlayDraw)'s net block has the
 * first four cells back.
 *
 * Arguments:
 * 0: The walking view <DISPLAY>
 * 1: Its rows (FUNC(overlayRows)) <HASHMAP>
 * 2: The radio rows, FUNC(netChannels)'s; [] for none <ARRAY>
 * 3: The draw's base key [placement key, rows, ground, ink] <ARRAY>
 * 4: The net block redrew its cells this time <BOOL>
 * 5: Every radio row, for the page count - a pair of side panels shows 1-2 on
 *    the left, 3-4 on the right (FUNC(overlayPair)) and turns them together
 *    <ARRAY> (optional, default the rows)
 *
 * Return Value:
 * None
 *
 * Example:
 * [_display, _rows, _radioRows, _base, _netsFresh] call tacbft_devices_fnc_overlayRadioRows
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]], ["_rows", createHashMap, [createHashMap]], ["_radioRows", [], [[]]], ["_base", [], [[]]], ["_netsFresh", false, [false]], ["_allRows", nil, [[]]]];

if (isNil "_allRows") then {_allRows = _radioRows};
private _pages = [_allRows] call FUNC(radioPages);
private _page = (GVAR(netPage) min (_pages - 1)) max 0;
private _fresh = [_display, "radioRows", [_base, _radioRows, _page, GVAR(netRiskStamp)]] call EFUNC(tacpad,changed);
if (!_fresh && !_netsFresh) exitWith {};

private _fnc_hideCell = {
    params ["_i"];
    {
        (_display displayCtrl _x) ctrlShow false;
    } forEach [IDC_OVERLAY_NETEDGE(_i), IDC_OVERLAY_NET(_i), IDC_OVERLAY_NETNUM(_i), IDC_OVERLAY_NETNAME(_i), IDC_OVERLAY_NETRX(_i), IDC_OVERLAY_NETRO(_i), IDC_OVERLAY_NETMUTE(_i)];
    [_display, _i, []] call FUNC(netRiskBar);
};

if (_radioRows isEqualTo []) exitWith {
    for "_i" from NET_PAGE_SIZE to OVERLAY_RADIO_CELLS - 1 do {[_i] call _fnc_hideCell};
    for "_r" from 0 to RADIO_OVERLAY_ROWS - 1 do {(_display displayCtrl IDC_OVERLAY_RADIONAME(_r)) ctrlShow false};
};

_base params ["", "", "_ground", "_ink"];
private _solid = [_ground # 0, _ground # 1, _ground # 2, 1];
private _gapX = _rows get "gapX";
private _gapY = _rows get "gapY";
private _textH = _rows get "textH";
private _textW = _textH * pixelW / pixelH;
private _edgeW = NET_EDGE_PX * pixelW;
private _edgeH = NET_EDGE_PX * pixelH;
(_rows get "nets") params ["_nx", "_ny", "_nw", "_nh"];
private _count = count _radioRows;
private _cellH = (_rows get "netCellH") min ((_nh - (_count + 1) * _gapY) / _count);
// The name cell takes the widest name shown (PRC152, user 2026-12-22), never
// less than RADIO_LABEL_K; the gaps stay as they are.
private _labelW = RADIO_LABEL_K * _textW;
{
    if (_forEachIndex >= RADIO_OVERLAY_ROWS) then {break};
    private _nameCtrl = _display displayCtrl IDC_OVERLAY_RADIONAME(_forEachIndex);
    _nameCtrl ctrlSetFontHeight _textH;
    _nameCtrl ctrlSetText (_x # 0);
    _labelW = _labelW max (ctrlTextWidth _nameCtrl + 2 * NET_LABEL_GAP_K * _textW);
} forEach _radioRows;
// TWO FLIGHT PANELS (FUNC(pairRadioRows)): each row's chips split, THE FIRST
// HALF ON THE LEFT PANEL, the rest on the right (user, 2026-12-24: "the left
// side device should always be channel 1, channel 2, right side device 3, 4").
private _role = _rows getOrDefault ["role", ""];
private _shown = [RADIO_OVERLAY_CHIPS, RADIO_OVERLAY_CHIPS / OVERLAY_SLOTS] select (_role isNotEqualTo "");
private _skip = [0, _shown] select (_role isNotEqualTo "" && {!GVAR(overlayLeft)});
private _cellW = (_nw - _labelW - (_shown + 2) * _gapX) / _shown;
(_display displayCtrl IDC_OVERLAY_NETPAGE) ctrlShow false;

for "_r" from 0 to RADIO_OVERLAY_ROWS - 1 do {
    private _nameCtrl = _display displayCtrl IDC_OVERLAY_RADIONAME(_r);
    private _row = _radioRows param [_r, []];
    private _y0 = _ny + _gapY + _r * (_cellH + _gapY);
    if (_row isEqualTo []) then {
        _nameCtrl ctrlShow false;
    } else {
        _nameCtrl ctrlSetPosition [_nx + _gapX, _y0, _labelW, _cellH];
        _nameCtrl ctrlSetFontHeight _textH;
        _nameCtrl ctrlSetText (_row # 0);
        _nameCtrl ctrlSetTextColor _ink;
        _nameCtrl ctrlCommit 0;
        _nameCtrl ctrlShow true;
    };
    private _chips = (_row param [2, []]) select [_page * RADIO_OVERLAY_CHIPS + _skip, _shown];
    for "_j" from 0 to RADIO_OVERLAY_CHIPS - 1 do {
        private _i = _r * RADIO_OVERLAY_CHIPS + _j;
        private _chip = _chips param [_j, []];
        if (_chip isEqualTo []) then {
            [_i] call _fnc_hideCell;
            continue;
        };
        _chip params ["_name", "_on", "_ear", "_tx"];
        private _edge = _display displayCtrl IDC_OVERLAY_NETEDGE(_i);
        private _cell = _display displayCtrl IDC_OVERLAY_NET(_i);
        private _label = _display displayCtrl IDC_OVERLAY_NETNAME(_i);
        private _rx = _display displayCtrl IDC_OVERLAY_NETRX(_i);
        {(_display displayCtrl _x) ctrlShow false} forEach [IDC_OVERLAY_NETNUM(_i), IDC_OVERLAY_NETRO(_i), IDC_OVERLAY_NETMUTE(_i)];

        private _x0 = _nx + 2 * _gapX + _labelW + _j * (_cellW + _gapX);
        private _outline = switch (true) do {
            case (_tx): {COLOUR_TX};
            case (_on): {COLOUR_NET_OK};
            default {COLOUR_DIM};
        };
        private _fill = [[_solid, _ink] select _on, COLOUR_TX] select _tx;
        private _text = [[_ink, _ground] select _on, COLOUR_TEXT] select _tx;
        private _bx = _x0 + _edgeW;
        private _by = _y0 + _edgeH;
        private _bw = _cellW - 2 * _edgeW;
        private _bh = _cellH - 2 * _edgeH;
        _edge ctrlSetPosition [_x0, _y0, _cellW, _cellH];
        _edge ctrlSetBackgroundColor _outline;
        _cell ctrlSetPosition [_bx, _by, _bw, _bh];
        _cell ctrlSetBackgroundColor _fill;

        // ONE TEXT SIZE ON EVERY CHIP (user, 2026-12-24: "Channel 1, channel
        // 2. There are different fonts"): the ear's letter (L, R, B; user,
        // 2026-12-24: "just put an icon there that is just the letter") in its
        // square at the chip's end at the same size, and a name wider than its
        // room is cut short, never shrunk.
        private _tagW = [0, _bh * pixelW / pixelH] select (_ear isNotEqualTo "");
        private _room = _bw - _tagW;
        _label ctrlSetText ([_name, format ["%1 %2", NET_TX_TAG, _name]] select _tx);
        _label ctrlSetFontHeight _textH;
        _label ctrlSetPosition [_bx, _by, _room, _bh];
        _label ctrlCommit 0;
        private _fit = _room - 2 * NET_LABEL_GAP_K * _textW;
        private _shown = ctrlText _label;
        while {count _shown > 1 && {ctrlTextWidth _label > _fit}} do {
            _shown = _shown select [0, count _shown - 1];
            _label ctrlSetText _shown;
        };
        _label ctrlSetTextColor _text;
        _rx ctrlSetPosition [_bx + _room, _by, _tagW, _bh];
        _rx ctrlSetText _ear;
        _rx ctrlSetBackgroundColor _fill;
        _rx ctrlSetFontHeight _textH;
        _rx ctrlSetTextColor ([COLOUR_DIM, _ground] select _on);
        {_x ctrlCommit 0} forEach [_edge, _cell, _label, _rx];
        {_x ctrlShow true} forEach [_edge, _cell, _label];
        _rx ctrlShow (_ear isNotEqualTo "");
        // The transmit risk (FUNC(setNetRisk)): the channel by its name.
        [_display, _i, [_bx, _by, _bw, _bh], [_name] call FUNC(netRisk)] call FUNC(netRiskBar);
    };
};
