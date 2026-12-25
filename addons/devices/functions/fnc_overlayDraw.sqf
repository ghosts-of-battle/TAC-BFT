#include "script_component.hpp"
/*
 * Author: YonV
 * Redraws the walking view - the status cells, the squad list and the talking
 * chip, the call strip, the nets - and puts the map back on the player.
 *
 * THE CONTROLS ARE THE LAYER'S OWN, MADE ONCE (overlay.hpp); a tick only sets
 * their text, colour, position and visibility. Each section - the status
 * row, the call strip, the squad list, the talking chip, the nets - works out
 * what it would show and sets it only when that differs from what it set
 * last (EFUNC(tacpad,changed), code review R8), so a still screen costs the
 * reading and nothing more. A new placement (FUNC(overlayPlace), whose key is
 * part of every section's) sets every section again.
 *
 * THE STATUS ROW IS THE TOP BAR, NO NOTIFICATION LINE (user, 2026-10-21).
 * Notifications pop up top right on the game screen only. The cells are
 * FUNC(overlayProviders)': NET is the custom channels in use, GPS the grid.
 *
 * NET CELLS ARE SQUARE (user, 2026-10-19), ONE PER VOICE NET THE PLAYER IS
 * ON (FUNC(overlayNets), docs/DESIGN_VOICE.md "Nets on the devices"), each
 * "<N> <NAME>" with N its SELECT NET key. The outline is a block in the net's
 * state colour (FUNC(netOutline): green good, amber weak, red no
 * route, dim muted) with the label inset over it by NET_EDGE_PX - never
 * hidden. The active net is filled light with dark text; a muted net's name
 * is dim; the small tag at the right is the net's ear (L / B / R), and a
 * grey R at the left marks a receive-only net (radio silence). A RING cell (one the
 * "netRing" call hook adds, FUNC(netEntries)) is in the alert colour.
 *
 * THE CALL STRIP along the map's bottom and the call's picture are the mod's
 * that added calling (tacbft_tacpad_callHooks "line" and "walkWindow" -
 * TAC-VOIP; DESIGN_OS.md O27): with none, neither is ever shown. The RADIO
 * app (FUNC(radioDraw)) takes the map, the squad list and the net row while
 * it is open.
 *
 * TWO DEVICES (OVERLAY_SLOTS): each draws the same rows. A device's app page
 * (F5 / F6, FUNC(overlayPage)) takes its map first; the RADIO app and the
 * call's picture are the first device's only. Two flight panels are one
 * device (FUNC(overlayPair)): the F-key panel (slot 0) the apps and the status
 * row, the map panel the map; the radio rows split between them
 * (FUNC(pairRadioRows)). A flight panel's status row is in words, no icons, no
 * "--" cells. A flight panel's page is layout A
 * (FUNC(sidePage)) and keeps the chips. Every chip shows its transmit risk
 * (FUNC(netRisk), FUNC(netRiskBar)).
 *
 * Arguments:
 * 0: The layer's display <DISPLAY>
 * 1: Slot, 0 or 1 <NUMBER> (optional, default 0)
 *
 * Return Value:
 * None
 *
 * Example:
 * [_display, 0] call tacbft_devices_fnc_overlayDraw
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]], ["_slot", 0, [0]]];

if (isNull _display) exitWith {};

([] call EFUNC(tacpad,theme)) params ["_ground", "_ink"];
private _dim = [_ink # 0, _ink # 1, _ink # 2, OVERLAY_DIM_ALPHA];
// The squad list and the talking box on a wash of the ground (notes,
// 2026-10-30), so they read over any map.
private _wash = [_ground # 0, _ground # 1, _ground # 2, OVERLAY_WASH_ALPHA];
private _rows = [ctrlPosition (_display displayCtrl IDC_OVERLAY_GROUND)] call FUNC(overlayRows);
// The frame's key legends read it (FUNC(hintDraw)).
_display setVariable [QGVAR(role), _rows getOrDefault ["role", ""]];
private _rf = missionNamespace getVariable [QGVAR(overlayRf), createHashMap];
private _gapX = _rows get "gapX";
private _gapY = _rows get "gapY";
private _portrait = _rows get "portrait";
private _textH = _rows get "textH";
// Every section's key starts here: the placement, the rows and the scheme.
private _base = [GVAR(overlayKeys) param [_slot, ""], _rows, _ground, _ink];
// The RADIO app is the first device's.
private _radio = GVAR(radioOpen) && _slot isEqualTo 0;

// ------------------------------------------------------------ status ----
// THE OLD TOP BAR (user, 2026-10-21): icon and value; dim when the source
// is absent, amber on a warning, the whole cell red on an alert.
// AN ICON, NOT THE WORD (user, 2026-12-04; docs/DESIGN_PHONE_WALKING.md,
// phone_screen.png): a cell whose key has a texture (GVAR(overlayIcons),
// FUNC(overlayStatus)) shows that small picture and the value, the picture
// in the text's colour; a cell with none keeps its word. The picture is a
// square of pixels STATUS_ICON_K of the type's height, and the pair is
// centred: the value's box starts the icon and its air in from the cell's
// left and centres its text, so the icon sits that far left of the text.
private _status = [] call FUNC(overlayStatus);
// A FLIGHT PANEL'S LINE: THE GRID, THE HEADING, THE BATTERY, ONE LINE, NO
// WORDS (user, 2026-12-24: "I don't need you to put the word grid next to
// the grid ... the battery icon on there with the percent next to it"): the
// values only, the battery with its icon - always, "--" with no level (an
// aircraft's crew, user 2026-12-24: "The battery icon is now gone"); another
// cell with nothing to say ("--") left out.
if (_portrait) then {
    _status = (_status select {(_x # 0) in PANEL_STATUS_CELLS && {(_x # 1) isNotEqualTo STATUS_NO_VALUE || (_x # 0) isEqualTo BATT_ICON}}) apply {
        ["", _x # 1, _x # 2, ["", _x # 3] select ((_x # 0) isEqualTo BATT_ICON)]
    };
};
// THE STATUS LINE ON THE MAP PANEL, over its map (user, 2026-12-24: "the grid
// and the heading. That should be the top of the map"); none on the app panel.
if ((_rows getOrDefault ["role", ""]) isEqualTo PAIR_ROLE_MAIN) then {_status = []};
private _statusRects = _rows get "status";
// ONE LINE, ONE SIZE (user, 2026-10-31: "one line ... the same font in a
// single line"; then "font too small"): every cell is measured at the row's
// size first, and the one size they all get is the row's shrunk only as far
// as the WHOLE line needs - on the phone's one row each cell is as wide as
// its own text (BATT wide, MSG narrow), so the shrink is the line's overflow,
// not the widest cell's share; a portrait screen keeps its grid of equal
// cells and shrinks by the worst cell. A gutter in from each edge either
// way, so neighbours never touch.
// EVEN SPACING (user, 2026-11-01: "Drop GPS, space the rest"): on the one row
// the strip's spare width is one equal air between every two words and at
// both ends, each cell its word plus that air, word centred.
if ([_display, "status", [_base, _status]] call EFUNC(tacpad,changed)) then {
    private _shown = (count _status) min OVERLAY_STATUS_CELLS min (count _statusRects);
    private _fit = 1;
    // The icon and the air after it, at the row's size.
    private _iconW = _textH * STATUS_ICON_K * pixelW / pixelH;
    private _iconRoom = _iconW * (1 + STATUS_ICON_GAP_K);
    private _textWs = [];
    for "_i" from 0 to _shown - 1 do {
        private _cell = _display displayCtrl IDC_OVERLAY_CELL(_i);
        (_status select _i) params ["_word", "_value", "", ["_texture", "", [""]]];
        private _hasIcon = _texture isNotEqualTo "";
        _cell ctrlSetFontHeight _textH;
        _cell ctrlSetText ([format ["%1 %2", _word, _value], _value] select (_hasIcon || _word isEqualTo ""));
        private _textW = ctrlTextWidth _cell;
        _textWs pushBack _textW;
        private _lineW = _textW + ([0, _iconRoom] select _hasIcon);
        private _inner = ((_statusRects param [_i, [0, 0, 0, 0]]) select 2) - 2 * _gapX;
        if (_inner > 0 && _lineW > _inner) then {_fit = _fit min (_inner / _lineW)};
    };
    // Equal cells, as the design draws them.
    private _lineRects = _statusRects;
    for "_i" from 0 to (OVERLAY_STATUS_CELLS - 1) do {
        private _cell = _display displayCtrl IDC_OVERLAY_CELL(_i);
        private _back = _display displayCtrl IDC_OVERLAY_CELLBACK(_i);
        private _icon = _display displayCtrl IDC_OVERLAY_CELLICON(_i);
        if (_i >= _shown) then {
            {_x ctrlShow false} forEach [_cell, _back, _icon];
            continue;
        };
        (_status select _i) params ["", "", "_state", ["_texture", "", [""]]];
        (_lineRects param [_i, [0, 0, 0, 0]]) params ["_cx", "_cy", "_cw", "_ch"];
        private _hasIcon = _texture isNotEqualTo "";
        private _colour = [_dim, _ink, COLOUR_WARN, COLOUR_TEXT] select (_state max STATE_OFF min STATE_ALERT);
        // The alert red is the block's, the cell's whole size.
        _back ctrlSetPosition [_cx, _cy, _cw, _ch];
        _back ctrlSetBackgroundColor ([[0, 0, 0, 0], COLOUR_ALERT] select (_state isEqualTo STATE_ALERT));
        _back ctrlCommit 0;
        _back ctrlShow true;
        private _shift = [0, _iconRoom * _fit] select _hasIcon;
        _cell ctrlSetPosition [_cx + _shift, _cy, _cw - _shift, _ch];
        _cell ctrlCommit 0;
        _cell ctrlSetFontHeight (_textH * _fit);
        _cell ctrlSetTextColor _colour;
        _cell ctrlSetBackgroundColor [0, 0, 0, 0];
        _cell ctrlShow true;
        if (_hasIcon) then {
            private _side = _iconW * _fit;
            private _sideH = _side * pixelH / pixelW;
            private _lineW = _shift + (_textWs select _i) * _fit;
            _icon ctrlSetPosition [_cx + (_cw - _lineW) / 2, _cy + (_ch - _sideH) / 2, _side, _sideH];
            _icon ctrlSetText _texture;
            _icon ctrlSetTextColor _colour;
            _icon ctrlCommit 0;
        };
        _icon ctrlShow _hasIcon;
    };
    // The rule between two cells of a row.
    for "_i" from 0 to (OVERLAY_STATUS_SEPS - 1) do {
        private _sep = _display displayCtrl IDC_OVERLAY_SEP(_i);
        (_statusRects param [_i, [0, 0, 0, 0]]) params ["_ax", "_ay", "_aw", "_ah"];
        private _nextY = (_statusRects param [_i + 1, [0, -1, 0, 0]]) select 1;
        private _on = (_i + 1) < _shown && _nextY isEqualTo _ay;
        _sep ctrlSetPosition [_ax + _aw + (_gapX - pixelW) / 2, _ay, pixelW, _ah];
        _sep ctrlCommit 0;
        _sep ctrlSetBackgroundColor _dim;
        _sep ctrlShow _on;
    };
};

// ------------------------------------------------ another addon's screen ----
// A SCREEN ANOTHER ADDON PUTS OVER THE MAP (2026-11-07: the AiTR patient
// vitals, tacbft_app_medic): GVAR(overlayScreens), id -> code called with
// [display, rows, allowed] that draws its own controls over rows' "map" when
// allowed and it is on, clears them otherwise, and answers whether it drew.
// The RADIO app comes first, then the device's own app page (F5 / F6,
// FUNC(overlayPage)); the first screen that draws takes the room.
private _taken = [_display, _rows, !_radio, _slot] call FUNC(overlayPage);
{
    if ([_display, _rows, !_radio && !_taken] call _y) then {_taken = true};
} forEach GVAR(overlayScreens);

// -------------------------------------------------------------- call ----
private _app = _radio || _taken;
// A SIDE PANEL'S PAGE KEEPS THE RADIO CHIPS (layout A, FUNC(sidePage)): it
// takes the room between the status row and the chips. The RADIO app and the
// phone's page take the chips' row too.
private _netsOff = _radio || {_taken && !_portrait};
// What the call strip says comes from the mod that added calling (the "line"
// call hook - TAC-VOIP); with none it is never shown.
private _voiceLine = [] call (EGVAR(tacpad,callHooks) getOrDefault ["line", {""}]);
if ([_display, "call", [_base, _voiceLine, _app]] call EFUNC(tacpad,changed)) then {
    private _callCtrl = _display displayCtrl IDC_OVERLAY_CALL;
    _callCtrl ctrlSetStructuredText parseText _voiceLine;
    _callCtrl ctrlShow (_voiceLine isNotEqualTo "" && !_app);
};

// -------------------------------------------------------- quick answers ----
// WHAT A SUPPORT ASSET ASKS, ON THE KEYS (user, 2026-11-06): above the call
// strip until it is answered (FUNC(overlayAsk)). The RADIO app keeps the keys
// while it is open, so the strip waits under it.
private _askLine = [] call FUNC(overlayAsk);
if ([_display, "ask", [_base, _askLine, _app]] call EFUNC(tacpad,changed)) then {
    private _askCtrl = _display displayCtrl IDC_OVERLAY_ASK;
    _askCtrl ctrlSetStructuredText parseText _askLine;
    // Not on the map panel of two flight panels (user, 2026-12-24: "REPLY
    // CASEVAC ... should not be on the map screen"): the replies are on the
    // panel reading the message (FUNC(sidePage)).
    _askCtrl ctrlShow (_askLine isNotEqualTo "" && !_app && {(_rows getOrDefault ["role", ""]) isNotEqualTo PAIR_ROLE_EXT});
};

// ----------------------------------------------------------- key hints ----
// What each key does now, beside it (FUNC(hintWords)): a question's answers
// on their keys, and with the setting the apps and pages.
[_display, [false, _slot] call FUNC(hintWords)] call FUNC(hintDraw);
// The page's pop-up hint, the first time (FUNC(tipSmall)).
if (_slot isEqualTo 0) then {[] call FUNC(tipSmall)};

// ------------------------------------------------------ squad and chip ----
// The list hugs its lines over the map, on every device (user, 2026-11-09:
// the side devices' map fills the screen).
private _perColumn = _rows get "squadRows";
private _members = [_rf] call FUNC(overlaySquad);
// THE SAME FLAGS ON THE MAP'S MEMBER ICONS (the design, "Map": red + wounded,
// dashed icon = no link): left on the map control for BFT's draw.
if (!isNil QEFUNC(bft,drawMembers)) then {
    {[_display displayCtrl _x, _rf] call FUNC(overlayMarks)} forEach OVERLAY_MAP_IDCS;
};
private _lineH = _rows get "lineH";
// NOT ON THE FLIGHT DEVICES (user, 2026-12-22: on the flight phone "the squad
// window needs to not be here ... taking up too much of my screen").
private _noSquad = _app || {[] call FUNC(overlayFlying)};
if ([_display, "squad", [_base, _members, _noSquad]] call EFUNC(tacpad,changed)) then {
    {
        private _ctrl = _display displayCtrl _x;
        private _rect = (_rows get "squad") param [_forEachIndex, []];
        if (_rect isEqualTo []) then {continue};
        private _chunk = _members select [_forEachIndex * _perColumn, _perColumn];
        if (_noSquad || {_chunk isEqualTo []}) then {
            _ctrl ctrlShow false;
            continue;
        };
        _ctrl ctrlSetStructuredText parseText (_chunk joinString "<br/>");
        _ctrl ctrlSetBackgroundColor [_ground # 0, _ground # 1, _ground # 2, LIST_GROUND_ALPHA];
        _ctrl ctrlSetPosition [_rect # 0, _rect # 1, _rect # 2, (count _chunk) * _lineH + _gapY];
        _ctrl ctrlCommit 0;
        _ctrl ctrlShow true;
    } forEach [IDC_OVERLAY_SQUAD, IDC_OVERLAY_SQUAD2];
};

private _chip = [] call FUNC(overlayTalker);
if ([_display, "talk", [_base, _chip, _app]] call EFUNC(tacpad,changed)) then {
    private _talk = _display displayCtrl IDC_OVERLAY_TALK;
    _talk ctrlSetBackgroundColor _wash;
    _talk ctrlSetStructuredText parseText _chip;
    _talk ctrlShow (_chip isNotEqualTo "" && !_app);
};
// The map, hidden while an app covers it (FUNC(overlayMap)), and while the
// device boots: the map control draws over the boot screen (user, 2026-12-06:
// "the phone boot up was hidden behind the map"; FUNC(boot)).
private _map = [_display, !_app && CBA_missionTime >= GVAR(bootUntil)] call FUNC(overlayMap);

// ---------------------------------------------------------------- nets ----
// One row of equal cells on the phone, two columns on a portrait screen.
// ONE PAGE OF THE EIGHT NET BUTTONS (user, 2026-11-07; FUNC(netButtons)):
// the page's four chips (FUNC(overlayNets)), and while more
// than one page has nets the page marker "2/3" - at the phone row's right
// end, in its own row under a portrait screen's 2 x 2 cells. The device
// arrows turn the page (FUNC(netPageStep)).
// TFAR AND ACRE: a row per radio instead (FUNC(overlayRadioRows), after this
// block, which then only hides its cells).
// TWO FLIGHT PANELS AS ONE (FUNC(overlayRows), "role"): the radio rows split
// between them (FUNC(pairRadioRows)); game voice's net buttons 1-2 under the
// F-key panel, 3-4 under the map panel, the page marker under the F-key one.
private _role = _rows getOrDefault ["role", ""];
private _allRadio = [[] call FUNC(netChannels), []] select _netsOff;
private _radioMode = _allRadio isNotEqualTo [];
private _radioRows = [_allRadio, _role] call FUNC(pairRadioRows);
private _buttons = [] call FUNC(netButtons);
_buttons params ["", "_page", "_pages"];
private _nets = [[_buttons] call FUNC(overlayNets), []] select (_netsOff || _radioMode);
switch (_role) do {
    case PAIR_ROLE_MAIN: {_nets = _nets select [0, PAIR_NETS]};
    case PAIR_ROLE_EXT: {_nets = _nets select [PAIR_NETS, PAIR_NETS]};
};
private _paged = (count _pages > 1) && !_netsOff && !_radioMode && _role isNotEqualTo PAIR_ROLE_EXT;
private _mark = [format [NET_PAGE_MARK, (_pages find _page) + 1, count _pages], ""] select !_paged;
(_rows get "nets") params ["_nx", "_ny", "_nw", "_nh"];
// EQUAL CELLS ACROSS THE FULL WIDTH whatever the count (notes, 2026-10-30):
// a page's four on the phone's one row (user, 2026-10-31), two columns of two
// on a portrait screen; an empty one is a dim outline. The RADIO app takes
// the row (no nets) and every cell hides.
private _cols = [NET_PAGE_SIZE, NET_COLS_PORTRAIT] select _portrait;
private _slots = [[NET_PAGE_SIZE, PAIR_NETS] select (_role isNotEqualTo ""), 0] select (_netsOff || _radioMode);
private _netRows = (ceil (_slots / _cols)) max 1;
private _gridRows = _netRows + NET_PAGE_MARK_ROWS * parseNumber (_portrait && _role isNotEqualTo PAIR_ROLE_EXT);
private _markW = [0, NET_PAGE_MARK_W * (_rows get "unitW") * (_rows get "textScale")] select (_paged && !_portrait);
private _cellW = (_nw - _markW - (_cols + 1) * _gapX) / _cols;
private _cellH = (_rows get "netCellH") min ((_nh - (_gridRows + 1) * _gapY) / _gridRows);
private _top = _ny + (_nh - _gridRows * _cellH - (_gridRows - 1) * _gapY) / 2;
private _edgeW = NET_EDGE_PX * pixelW;
private _edgeH = NET_EDGE_PX * pixelH;

// A cell is set only when the row would read differently.
// The transmit risk's stamp too (FUNC(setNetRisk)).
private _netsFresh = [_display, "nets", [_base, _nets, _netsOff, _mark, _radioMode, GVAR(netRiskStamp)]] call EFUNC(tacpad,changed);
if (_netsFresh) then {
    private _markCtrl = _display displayCtrl IDC_OVERLAY_NETPAGE;
    private _markRect = if (_portrait) then {
        [_nx + _gapX, _top + _netRows * (_cellH + _gapY), _nw - 2 * _gapX, _cellH]
    } else {
        [_nx + _nw - _markW, _top, _markW - _gapX, _cellH]
    };
    _markCtrl ctrlSetPosition _markRect;
    _markCtrl ctrlSetFontHeight _textH;
    _markCtrl ctrlSetText _mark;
    _markCtrl ctrlSetTextColor _ink;
    _markCtrl ctrlCommit 0;
    _markCtrl ctrlShow _paged;
};
// The text height as a width, for the air inside a chip's label.
private _textW = _textH * pixelW / pixelH;
for "_i" from 0 to ([-1, OVERLAY_NET_CELLS - 1] select _netsFresh) do {
    private _edge = _display displayCtrl IDC_OVERLAY_NETEDGE(_i);
    private _cell = _display displayCtrl IDC_OVERLAY_NET(_i);
    private _num = _display displayCtrl IDC_OVERLAY_NETNUM(_i);
    private _name = _display displayCtrl IDC_OVERLAY_NETNAME(_i);
    private _rx = _display displayCtrl IDC_OVERLAY_NETRX(_i);
    private _ro = _display displayCtrl IDC_OVERLAY_NETRO(_i);
    private _strike = _display displayCtrl IDC_OVERLAY_NETMUTE(_i);
    _strike ctrlShow false;
    [_display, _i, []] call FUNC(netRiskBar);
    if (_i >= _slots) then {
        {_x ctrlShow false} forEach [_edge, _cell, _num, _name, _rx, _ro];
        continue;
    };
    private _x0 = _nx + _gapX + (_i mod _cols) * (_cellW + _gapX);
    private _y0 = _top + (floor (_i / _cols)) * (_cellH + _gapY);
    // The cell's inside: the fill, the outline showing round it.
    private _bx = _x0 + _edgeW;
    private _by = _y0 + _edgeH;
    private _bw = _cellW - 2 * _edgeW;
    private _bh = _cellH - 2 * _edgeH;

    // AN EMPTY CELL IS A DIM OUTLINE on the ground, nothing in it.
    if ((_nets param [_i, []]) isEqualTo []) then {
        _edge ctrlSetPosition [_x0, _y0, _cellW, _cellH];
        _edge ctrlSetBackgroundColor _dim;
        _cell ctrlSetPosition [_bx, _by, _bw, _bh];
        _cell ctrlSetBackgroundColor [_ground # 0, _ground # 1, _ground # 2, 1];
        {_x ctrlCommit 0} forEach [_edge, _cell];
        _edge ctrlShow true;
        _cell ctrlShow true;
        {_x ctrlShow false} forEach [_num, _name, _rx, _ro];
        continue;
    };

    (_nets select _i) params ["_number", "", "_active", "", "", ["_ear", "", [""]], ["_muted", false, [false]], ["_kind", "", [""]]];
    private _ring = _kind isEqualTo NET_KIND_RING;
    // TALKING ON IT: the chip goes red with TX in front, whatever else it is.
    private _tx = (_nets select _i) param [9, false];
    private _receiveOnly = (_nets select _i) param [10, false];
    private _outline = [[_nets select _i] call FUNC(netOutline), COLOUR_TX] select _tx;
    private _fill = switch (true) do {
        case (_tx): {COLOUR_TX};
        case (_ring): {COLOUR_ALERT};
        case (_active): {_ink};
        default {[_ground # 0, _ground # 1, _ground # 2, 1]};
    };
    private _text = switch (true) do {
        case (_tx): {COLOUR_TEXT};
        case (_ring || _active): {[_ground, COLOUR_TEXT] select _ring};
        case (_muted): {_dim};
        default {_ink};
    };
    // THE NUMBER IS THE STATE'S COLOUR (docs/DESIGN_PHONE_WALKING.md, the
    // screen picture): the outline's, on the active chip too. A TX or RING
    // cell is filled with its outline's colour, so there the number is the
    // name's colour.
    private _numColour = [_outline, _text] select (_tx || _ring);
    // The receive-only R is grey on either fill: the fixed dim on the ground,
    // the ground dimmed on the active chip's ink.
    private _roColour = [COLOUR_DIM, [_ground # 0, _ground # 1, _ground # 2, OVERLAY_DIM_ALPHA]] select _active;

    _edge ctrlSetPosition [_x0, _y0, _cellW, _cellH];
    _edge ctrlSetBackgroundColor _outline;
    _cell ctrlSetPosition [_bx, _by, _bw, _bh];
    _cell ctrlSetBackgroundColor _fill;
    // THE LABEL STOPS SHORT OF THE EAR TAG (user, 2026-10-31: "overlapping
    // text" - "1 GHOST" ran under its B): the label's room ends where the
    // tag begins, the tag's own box carries the fill on to the cell's edge.
    private _tagW = [0, _textH + _edgeW] select (_ear isNotEqualTo "");
    private _labelW = _bw - _tagW;
    // THE LABEL IS THREE PARTS IN A LINE - number, name and, on a
    // receive-only net (radio silence), a grey R after the name - each measured as
    // drawn: shown, on the label's room, at the row's size.
    {
        _x ctrlSetPosition [_bx, _by, _labelW, _bh];
        _x ctrlSetFontHeight _textH;
        _x ctrlCommit 0;
        _x ctrlShow true;
    } forEach [_num, _name, _ro];
    // A radio channel's chip has no number (FUNC(netChannels)).
    private _numText = ["", str _number] select (_number > 0);
    if (_tx) then {_numText = trim format ["%1 %2", NET_TX_TAG, _numText]};
    _num ctrlSetText _numText;
    _name ctrlSetText ((_nets select _i) param [11, ""]);
    _ro ctrlSetText NET_RX_TAG;
    private _gap = NET_LABEL_GAP_K * _textW;
    private _numW = [0, (ctrlTextWidth _num) + _gap] select (_numText isNotEqualTo "");
    private _nameW = ctrlTextWidth _name;
    private _roW = [0, ctrlTextWidth _ro] select _receiveOnly;
    private _lineW = _numW + _nameW + ([0, _gap + _roW] select _receiveOnly);
    // A label wider than its room is set smaller by measure, every part by
    // the one ratio; the line is centred in the room.
    private _room = _labelW - 2 * _gapX;
    private _shrink = 1;
    if (_room > 0 && _lineW > _room) then {_shrink = _room / _lineW};
    private _slack = NET_LABEL_SLACK_K * _textW * _shrink;
    private _left = _bx + (_labelW - _lineW * _shrink) / 2;
    {
        _x params ["_part", "_offset", "_width", "_colour"];
        _part ctrlSetFontHeight (_textH * _shrink);
        _part ctrlSetPosition [_left + _offset * _shrink - _slack, _by, _width * _shrink + 2 * _slack, _bh];
        _part ctrlSetTextColor _colour;
    } forEach [
        [_num, 0, _numW, _numColour],
        [_name, _numW, _nameW, _text],
        [_ro, _numW + _nameW + _gap, _roW, _roColour]
    ];
    _rx ctrlSetPosition [_bx + _labelW, _by, _tagW, _bh];
    _rx ctrlSetText _ear;
    _rx ctrlSetBackgroundColor _fill;
    _rx ctrlSetFontHeight _textH;
    _rx ctrlSetTextColor ([COLOUR_DIM, _ground] select _active);
    {
        _x ctrlCommit 0;
    } forEach [_edge, _cell, _num, _name, _rx, _ro];
    _edge ctrlShow true;
    _cell ctrlShow true;
    _rx ctrlShow (_ear isNotEqualTo "");
    _ro ctrlShow _receiveOnly;
    // THE TRANSMIT RISK (owner, 2026-12-24; FUNC(setNetRisk)): a bar along the
    // chip's inside bottom, green clear, yellow risky, red dangerous. Not on a
    // RING cell, which is no net.
    if (!_ring) then {
        [_display, _i, [_bx, _by, _bw, _bh], [(_nets select _i) param [3, ""], (_nets select _i) param [11, ""]] call FUNC(netRisk)] call FUNC(netRiskBar);
    };
    // A MUTED NET IS STRUCK THROUGH (user, 2026-11-01: "red line through
    // muted channels"): a red bar the outline's thickness across the cell's
    // middle, over the dimmed name - as the tablet's row strikes it
    // (FUNC(tabletNets)). Not on a TX cell, which is already that red.
    if (_muted && !_tx) then {
        _strike ctrlSetPosition [_x0, _y0 + (_cellH - _edgeH) / 2, _cellW, _edgeH];
        _strike ctrlSetBackgroundColor COLOUR_ALERT;
        _strike ctrlCommit 0;
        _strike ctrlShow true;
    };
};
[_display, _rows, _radioRows, _base, _netsFresh, _allRadio] call FUNC(overlayRadioRows);

// ------------------------------------------------------- the RADIO app ----
// ------------------------------------------------- the call's picture ----
// Both on the first device only. The call's picture over everything, while a
// call is live, when a mod added calling (the "walkWindow" call hook - TAC-VOIP).
if (_slot isEqualTo 0) then {
    [_display, _rows] call FUNC(radioDraw);
    [_display, _rows get "map", 1 - (GVAR(overlayOpacity) max 0 min 1)] call (EGVAR(tacpad,callHooks) getOrDefault ["walkWindow", {false}]);
};

// ----------------------------------------------------------------- map ----
// Centring is FUNC(overlayFollow)'s, every frame on the map's Draw event;
// called here as well so the map is never left off-centre if a frame's Draw
// is skipped.
[_map] call FUNC(overlayFollow);
