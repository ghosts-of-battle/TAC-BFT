#include "script_component.hpp"
/*
 * Author: YonV
 * The tablet's net row (docs/images/voice_tablet_nets.png): one square cell
 * per voice net the player is on - the same nets the walking view shows, from
 * the same function (FUNC(overlayNets)), never a frequency. A CELL IS A
 * BUTTON (user, 2026-10-31: "the von chips should be clickable"): a press
 * makes that net the active one (FUNC(netSelect)), as its SELECT NET key
 * does; the frame's LEFT / RIGHT keys page the live tiles, not the nets.
 *
 * ALL EIGHT (user, 2026-12-13: "8 radio or von chips in this view"): every net
 * button at once (FUNC(netButtons)), numbered 1-8; with TFAR or ACRE a row per
 * radio carried, its layout's channels (FUNC(radioRowsDraw)).
 *
 * THE OUTLINE IS THE NET'S STATE, the walking view's answer (FUNC(netOutline)):
 * green good, amber weak, red no route (never hidden), dim muted.
 * Each label carries its SELECT NET number. The tag at a cell's right is its ear (L / B / R); a muted
 * net's name is dim; a ringing call with no call net yet is a RING cell in the
 * alert colour.
 *
 * DARK ROW, LIGHT ACTIVE CELL (art/images/tablet_screen.png): the row and the
 * idle cells are ink with labels in the ground colour; only the active net is
 * filled with the ground, its label in ink.
 *
 * Arguments:
 * 0: The row's body <CONTROL>
 * 1: The rows' last drawn keys <HASHMAP>
 * 3: The chips' font height, -1 for the one text size (the ATAK's is smaller) <NUMBER> (optional, default -1)
 * 2: The ATAK's radio chips (user, 2026-12-24): with TFAR or ACRE only, one
 *    chip a radio - its short name and channel - for the first TABLET_NET_STACK
 *    radios, stacked one above the other at the bottom; nothing without TFAR
 *    or ACRE ("the radio chips are only visible if TFAR or ACRE are loaded")
 *    <BOOL> (optional, default false)
 *
 * Return Value:
 * Redrawn <BOOL>
 *
 * Example:
 * [_body, _keys] call tacbft_devices_fnc_tabletNets
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_keys", createHashMap, [createHashMap]], ["_activeOnly", false, [false]], ["_fontH", -1, [0]]];
if (isNull _body) exitWith {false};

// TFAR and ACRE: a row of chips per radio carried (FUNC(radioRowsDraw)).
private _radioRows = [] call FUNC(netChannels);
if (_radioRows isNotEqualTo [] && !_activeOnly) exitWith {[_body, _keys, _radioRows] call FUNC(radioRowsDraw)};

// [label, active, outline, ear, muted, ring, transmitting, receive only,
// transmit risk (FUNC(netRisk))] per net button, [] for an empty one.
private _cells = if (_activeOnly) then {
    // THE ATAK'S CHIPS (user, 2026-12-24: "two chips ... one above the other
    // ... first radio, second radio. Or SR LR for TFAR"; "the second chip is
    // only loaded if there's an LR or a second radio"): each radio's lit
    // channel, its short name in front.
    ((_radioRows select [0, TABLET_NET_STACK]) apply {
        _x params ["_short", "", ["_chips", [], [[]]]];
        private _lit = _chips select {_x # 1};
        if (_lit isEqualTo []) then {[]} else {
            (_lit # 0) params ["_name", "", "_ear", "_tx"];
            private _label = format ["%1 %2", _short, _name];
            [[_label, format ["%1 %2", NET_TX_TAG, _label]] select _tx, true, [COLOUR_NET_OK, COLOUR_TX] select _tx, _ear, false, false, _tx, false, [_name] call FUNC(netRisk)]
        };
    }) select {_x isNotEqualTo []}
} else {
    ([[], true] call FUNC(overlayNets)) apply {
        if (_x isEqualTo []) then {[]} else {
            _x params ["", "_label", "_active", "", "", "_ear", "_muted", "_kind", "", ["_tx", false, [false]], ["_receiveOnly", false, [false]]];
            [[_label, format ["%1 %2", NET_TX_TAG, _label]] select _tx, _active, [[_x] call FUNC(netOutline), COLOUR_TX] select _tx, _ear, _muted, _kind isEqualTo NET_KIND_RING, _tx, _receiveOnly, [_x param [3, ""], _x param [11, ""]] call FUNC(netRisk)]
        };
    }
};

private _key = str [_cells, _activeOnly];
if (_key isEqualTo (_keys getOrDefault ["nets", ""])) exitWith {false};
_keys set ["nets", _key];

{ctrlDelete _x} forEach (allControls (ctrlParent _body) select {(ctrlParentControlsGroup _x) isEqualTo _body});
// The ATAK with no TFAR / ACRE radio: no chips at all.
if (_activeOnly && {_cells isEqualTo []}) exitWith {true};

([] call EFUNC(tacpad,theme)) params ["", "", "_accent", "_line"];
// The row is the scheme's bar (FUNC(theme)): _ink its colour, _solid what
// stands on it - the ink and the ground by day, dark with light words on a
// night scheme.
private _ink = ["bar"] call EFUNC(tacpad,theme);
private _solid = ["barText"] call EFUNC(tacpad,theme);
private _activeFill = ["barActive"] call EFUNC(tacpad,theme);
private _activeText = ["barActiveText"] call EFUNC(tacpad,theme);
(ctrlPosition _body) params ["", "", "_w", "_h"];
private _unitW = _w / TABLET_DESIGN_W;
private _gapX = TABLET_GAP * _unitW;
private _gapY = _h * TABLET_NET_GAP_Y / TABLET_ROW_NETS;

// The row is ink, so what is dim on it is the ground moved towards the ink by
// the shell's own dim mix - the "dim" token turned over.
private _dimOnInk = [0, 1, 2] apply {(_solid select _x) + ((_ink select _x) - (_solid select _x)) * MIX_DIM};
_dimOnInk pushBack 1;
// And on the active cell, which is the ground, the theme's own dim.
private _dimOnGround = ["dim"] call EFUNC(tacpad,theme);

// NO VOICE HERE AT ALL is a line across the row: no suite voice, ACRE or
// TFAR (EFUNC(common,netSystem)), or the server's voice cannot run on this
// machine (VOICE UNAVAILABLE).
private _noVoice = switch (true) do {
    case (([] call EFUNC(common,netSystem)) isEqualTo ""): {"NO VOICE ADDON"};
    case !(missionNamespace getVariable [QEGVAR(voice,active), true]): {TEXT_VOICE_UNAVAILABLE};
    default {""};
};
if (_cells isEqualTo [] && _noVoice isNotEqualTo "") exitWith {
    [_body, [_gapX, 0, _w - 2 * _gapX, _h], _noVoice, _dimOnInk, TEXT_BODY, true] call EFUNC(tacpad,drawText);
    true
};
// ON NO NET THE ROW KEEPS ITS SHAPE (review 2026-11-01, item 2.6): it was one
// "NO VOICE NET" line in a strip, and the row changed shape the moment a net
// appeared. Now the cells are drawn as usual and the first one is a dim cell
// reading NO NET - same height, same place.
private _noNet = _cells isEqualTo [];
// THE ATAK'S CHIP AS WIDE AS ITS WORDS at the one text size, grown to the
// left (user, 2026-12-24, S20: "The radio chip is unreadable" - the name was
// shrunk to fit a fixed width).
if (_activeOnly) then {
    private _chipH = (_h - (TABLET_NET_STACK + 1) * _gapY) / TABLET_NET_STACK;
    if (_fontH <= 0) then {_fontH = [] call EFUNC(tacpad,fontH)};
    private _need = selectMax (_cells apply {(_x # 0) getTextWidth [FONT_LABEL_BOLD, _fontH]}) / NET_CHIP_FIT_K + 2 * _chipH * pixelW / pixelH + 2 * _gapX;
    if (_need > _w) then {
        (ctrlPosition _body) params ["_bx", "_by"];
        _body ctrlSetPosition [(_bx - (_need - _w)) max 0, _by, _need, _h];
        _body ctrlCommit 0;
        _w = _need;
    };
};

// NO "0 <" / "> ." ENDS (user, 2026-10-21, the corners: the font has no
// arrow glyphs, so a bare "0" and "." sat in the screen's corners). The
// frame's own LEFT / RIGHT keys step the nets.

// EIGHT EQUAL CELLS ACROSS THE WIDTH whatever the count, the row's height,
// an empty one a dim outline. The legend - the keys - is a tooltip over the
// row: text only on hover.
// The ATAK's chips are stacked instead: the row's width each, TABLET_NET_STACK
// to the height, the last one at the bottom.
private _count = [NET_BUTTONS, count _cells] select _activeOnly;
private _cellW = [(_w - (_count + 1) * _gapX) / _count, _w - 2 * _gapX] select _activeOnly;
// THE CELLS FILL THE ROW (user, 2026-12-04: "never asked for these to be
// shorter the big gray box yes not the chips"): they were capped at a count
// of screen pixels, thin on a large screen.
private _cellH = [_h - 2 * _gapY, (_h - (TABLET_NET_STACK + 1) * _gapY) / TABLET_NET_STACK] select _activeOnly;
private _cellY = (_h - _cellH) / 2;
// The ear tag sits in a square at the cell's right end.
private _tagW = _cellH * pixelW / pixelH;

for "_i" from 0 to (_count - 1) do {
    private _rect = if (_activeOnly) then {
        [_gapX, _gapY + (TABLET_NET_STACK - _count + _i) * (_cellH + _gapY), _cellW, _cellH]
    } else {
        [_gapX + _i * (_cellW + _gapX), _cellY, _cellW, _cellH]
    };
    if ((_cells param [_i, []]) isEqualTo []) then {
        ([_body, _rect, _dimOnInk, RULE_THIN] call EFUNC(tacpad,drawFrame)) apply {_x ctrlSetTooltip TABLET_NET_LEGEND};
        if (_noNet && _i isEqualTo 0) then {
            ([_body, _rect, TEXT_NO_NET, _dimOnInk, TEXT_BODY, true, "center"] call EFUNC(tacpad,drawText)) ctrlSetTooltip TABLET_NET_LEGEND;
        };
        continue;
    };
    (_cells select _i) params ["_label", "_active", "_outline", "_ear", "_muted", "_ring", "_tx", "_receiveOnly", "_risk"];
    private _fill = switch (true) do {
        case (_tx): {COLOUR_TX};
        case (_ring): {COLOUR_ALERT};
        default {[_ink, _activeFill] select _active};
    };
    // A muted net's name is dim on the active cell too (user, 2026-11-01).
    private _text = switch (true) do {
        case (_ring || _tx): {COLOUR_TEXT};
        case (_active): {[_activeText, _dimOnGround] select _muted};
        case (_muted): {_dimOnInk};
        default {_solid};
    };

    ([_body, _rect, _fill] call EFUNC(tacpad,drawFill)) ctrlSetTooltip TABLET_NET_LEGEND;
    [_body, _rect, _outline, NET_EDGE_PX] call EFUNC(tacpad,drawFrame);
    // The label's box stops where the ear tag's begins (user, 2026-10-31:
    // "overlapping text"), so a long name never runs under the tag.
    // RECEIVE ONLY (radio silence, FUNC(overlayNets)): a grey R in a tag's square
    // at the LEFT end, the ear keeping the right.
    _rect params ["_cx", "_cy", "_cw", "_ch"];
    private _roW = [0, _tagW] select _receiveOnly;
    private _labelW = _cw - _roW - ([0, _tagW] select (_ear isNotEqualTo ""));
    ([_body, [_cx + _roW, _cy, _labelW, _ch], _label, _text, TEXT_BODY, true, "center"] call EFUNC(tacpad,drawText)) ctrlSetTooltip TABLET_NET_LEGEND;
    if (_ear isNotEqualTo "") then {
        [_body, [_cx + _cw - _tagW, _cy, _tagW, _ch], _ear, COLOUR_DIM, TEXT_BODY, true, "center"] call EFUNC(tacpad,drawText);
    };
    if (_receiveOnly) then {
        [_body, [_cx, _cy, _tagW, _ch], NET_RX_TAG, COLOUR_DIM, TEXT_BODY, true, "center"] call EFUNC(tacpad,drawText);
    };
    // THE TRANSMIT RISK (owner, 2026-12-24; FUNC(setNetRisk)): a bar along the
    // cell's inside bottom, green clear, yellow risky, red dangerous - as on the
    // walking devices (FUNC(netRiskBar)). Not on a RING cell, which is no net.
    if (!_ring) then {
        [_body, [_cx, _cy, _cw, _ch], _risk] call FUNC(tabletRiskBar);
    };
    // A MUTED NET IS STRUCK THROUGH (user, 2026-11-01: "when a channel is
    // muted put a red line through it"): one straight bar in the alert red,
    // the outline's thickness, across the cell's middle over the dimmed name -
    // the same strike as the phone's (FUNC(overlayDraw)). It was a stepped
    // diagonal ("what an ugly line"). Not on a TX cell, which is already red.
    if (_muted && !_tx) then {
        private _lineH = NET_EDGE_PX * pixelH;
        [_body, [_cx, _cy + (_ch - _lineH) / 2, _cw, _lineH], COLOUR_ALERT] call EFUNC(tacpad,drawFill);
    };
    // The press: the cell's number is its SELECT NET number. The ATAK's one
    // chip only says the net (owner, 2026-12-24: "I don't want a radio channel
    // changer").
    if (_activeOnly) then {continue};
    private _hit = [_body, _rect, {
        params ["_ctrl"];
        [_ctrl getVariable [QGVAR(netIndex), 0]] call FUNC(netSelect);
    }] call EFUNC(tacpad,drawHit);
    _hit setVariable [QGVAR(netIndex), _i + 1];
    _hit ctrlSetTooltip TABLET_NET_LEGEND;
};
// The ATAK's chips at its own text size, centred on their cells.
if (_activeOnly) then {
    {
        [_x, _fontH] call EFUNC(tacpad,textAt);
    } forEach (allControls (ctrlParent _body) select {(ctrlParentControlsGroup _x) isEqualTo _body && {!isNil {_x getVariable QEGVAR(tacpad,said)}}});
};

true
