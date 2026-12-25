#include "script_component.hpp"
/*
 * Author: YonV
 * What floats over the ATAK's map (the owner's mock-up, 2026-12-24, "I like it
 * all"):
 *
 *     across the top   a grey bar: CENTRE ON ME at its left edge, the layer
 *                      drop-down, the heading, the battery, the app icons bare - CHAT with its unread dot, CONTACTS,
 *                      ROUTES, MARKS, DRAW, LAYERS, MAP TOOLS - and MENU far right on
 *                      its dark square; the battery left of them when the
 *                      power addon is loaded
 *     down the left    the compass under the bar, the zoom pill under it when turned on
 *                      (tacbft_atak_zoomButtons, off: the wheel zooms); the
 *                      squad's names and the POINT box at the bottom
 *     bottom right     your readout in a small dark box: grid, MSL, speed (no heading: the bar has it)
 *                      and heading, speed
 *
 * All of it stays inside the case's opening, clear of the phones' round
 * corners (ATAK_CORNERS); the map itself fills the opening. The full screen's
 * buttons take presses (FUNC(press)); the walking view's are a picture. The
 * live parts are kept on the display for FUNC(chromeTick). The map is the
 * game's own; nothing here restyles it.
 *
 * NO GROUP OVER THE WHOLE MAP (owner's test, 2026-12-24: map tools, the tap
 * wheel, dragging and the wheel zoom all dead, windows that would not close).
 * A controls group takes every mouse press inside its rectangle, drawn or not
 * (tacpad gui.hpp, the reply box's lesson), and this used to be one group the
 * size of the opening. Each part is its own small group now - the buttons on
 * the left, the zoom pill, the camera dot, the icon row, the readout, the
 * radio chip - so a press anywhere else reaches the map.
 *
 * Arguments:
 * 0: Display <DISPLAY>
 * 1: Screen rectangle [x, y, w, h] (sizes scale to its width) <ARRAY>
 * 2: Takes presses <BOOL>
 * 3: Frame class (its camera edge and corners) <STRING>
 * 4: The opening's rectangle [x, y, w, h] <ARRAY> (optional, default the screen)
 *
 * Return Value:
 * Where notifications pop up on this screen [x, y, w, h] <ARRAY>
 *
 * Example:
 * [_display, _screenPos, true, "atakS20", _holePos] call tacbft_atak_fnc_chrome
 *
 * Public: No
 */

params [
    ["_display", displayNull, [displayNull]],
    ["_rect", [0, 0, 0, 0], [[]], 4],
    ["_interactive", false, [false]],
    ["_frame", "", [""]],
    ["_hole", [], [[]]]
];

if (isNull _display) exitWith {[]};
{ctrlDelete _x} forEach (_display getVariable [QGVAR(chrome), []]);
if (count _hole != 4) then {_hole = _rect};

_hole params ["_sx", "_sy", "_sw", "_sh"];
([_rect] call FUNC(unit)) params ["_ux", "_uy"];
private _groups = [];
_display setVariable [QGVAR(chrome), _groups];
// The part being drawn: its group and where it sits in the opening. Every box
// below is in the opening's own coordinates; the helpers move it into the part.
private _group = controlNull;
private _ox = 0;
private _oy = 0;
private _fnc_part = {
    params ["_box"];
    _box params ["_bx", "_by", "_bw", "_bh"];
    _group = _display ctrlCreate [QEGVAR(tacpad,bodyPlain), -1];
    _group ctrlSetPosition [_sx + _bx, _sy + _by, _bw, _bh];
    _group ctrlCommit 0;
    _groups pushBack _group;
    _ox = _bx;
    _oy = _by;
};
private _fnc_in = {
    params ["_box"];
    [(_box # 0) - _ox, (_box # 1) - _oy, _box # 2, _box # 3]
};
private _live = createHashMap;
_display setVariable [QGVAR(live), _live];

private _ground = ["ground"] call EFUNC(tacpad,theme);
private _ink = ["ink"] call EFUNC(tacpad,theme);
private _accent = ["accent"] call EFUNC(tacpad,theme);
private _fnc_alpha = {
    params ["_rgba", "_alpha"];
    (_rgba select [0, 3]) + [_alpha]
};
private _boxGround = [_ground, READOUT_ALPHA] call _fnc_alpha;
// The top bar's words and icons, lifted toward white on a night scheme (user,
// 2026-12-24: "at night, I need that text to be a brighter color"); a night
// scheme's ground is darker than its ink (tacbft_tacpad_fnc_theme).
private _night = ((_ground # 0) + (_ground # 1) + (_ground # 2)) < ((_ink # 0) + (_ink # 1) + (_ink # 2));
private _barInk = [_ink, ([0, 1, 2] apply {(_ink # _x) + (1 - (_ink # _x)) * BAR_NIGHT_LIFT}) + [1]] select _night;
_live set ["barInk", _barInk];

// Clear of the round corners.
(((createHashMapFromArray ATAK_CORNERS) getOrDefault [_frame, [0, 0]])) params ["_sideU", "_tbU"];
private _leftU = _sideU + EDGE_U;
private _rightU = _sideU + EDGE_U;
private _widthU = _sw / _ux;

// A filled disc, its diameter across in UI units, centred on a point of the group.
private _fnc_disc = {
    params ["_cx", "_cy", "_d", "_colour"];
    private _boxW = _d / DISC_FILL;
    private _boxH = _boxW * pixelH / pixelW;
    [_group, [_cx - _ox - _boxW / 2, _cy - _oy - _boxH / 2, _boxH], DISC_TEX, _colour] call EFUNC(tacpad,drawIcon)
};
// An icon centred on a point, its height in design px.
private _fnc_icon = {
    params ["_cx", "_cy", "_sizeU", "_texture", "_colour"];
    private _h = _sizeU * _uy;
    [_group, [_cx - _ox - _sizeU * _ux / 2, _cy - _oy - _h / 2, _h], _texture, _colour] call EFUNC(tacpad,drawIcon)
};
// A press on the full screen.
private _fnc_hit = {
    params ["_box", "_id", "_label"];
    if (!_interactive) exitWith {};
    private _hit = [_group, [_box] call _fnc_in, {
        params ["_ctrl"];
        [ctrlParent _ctrl, _ctrl getVariable [QGVAR(id), ""]] call FUNC(press);
    }] call EFUNC(tacpad,drawHit);
    _hit setVariable [QGVAR(id), _id];
    // Its name after a rest of HELP_WAIT (user, 2026-12-24: icons give help).
    [_hit, _label] call EFUNC(tacpad,hoverHelp);
};
// A button's box in UI units from its design-px box.
private _fnc_box = {
    params ["_xU", "_yU", "_wU", "_hU"];
    [_xU * _ux, _yU * _uy, _wU * _ux, _hU * _uy]
};

// THE BMS HANDHELD'S FULL SCREEN (FUNC(bmsOpen)): CENTRE ON ME and the zoom
// pill only - its apps are on its keys - and the readout.
private _bms = _interactive && GVAR(bms);

private _rowTopU = _tbU + TOOL_TOP_U;
private _rowMidU = _rowTopU + MENU_BOX_U / 2;
private _lineH = [TEXT_BODY] call EFUNC(tacpad,textH);
// THE ATAK'S ONE TEXT SIZE (user, 2026-12-24, S20: "All same font and font
// size"; "the largest fucking font known to man"; S23: "too small now"):
// ATAK_TEXT_U of the screen's design units, so it scales with each phone's
// screen, for the top bar's heading and battery, the readout, the radio chip
// and the squad list (FUNC(walkTick), FUNC(onLoad)).
private _atakFontH = ATAK_TEXT_U * ATAK_TEXT_K * _uy;
_live set ["textH", _atakFontH];
// The readout and the squad list (user, 2026-12-24: "The where I'm pointing at
// is fine. But the squad text is too huge. The where I'm at is too huge").
private _listFontH = ATAK_LIST_U * ATAK_TEXT_K * _uy;
private _listLineH = _lineH * _listFontH / ([] call EFUNC(tacpad,fontH));
// The compass column: as wide as the wider of the needle and a button. The
// needle HANDHELD_COMPASS_K of its size (user, 2026-12-24: "Make it 25%
// smaller on all the handheld devices").
private _compassLineH = _lineH * HANDHELD_COMPASS_K;
([_compassLineH] call EFUNC(tacpad,compassSize)) params ["_compassW", "_compassH"];
private _compassWU = _compassW / _ux;
private _compassHU = _compassH / _uy;
private _colU = BTN_U max _compassWU;

// THE LINE OF CONTROLS (user, 2026-12-24: "make sure they're aligned. They're
// all very crooked"): CENTRE ON ME and the layer drop-down centred on the
// bar's middle.
private _ctlMidU = _rowMidU;
// THE COMPASS UNDER THE BAR, top left, on the map where it can be seen (user,
// 2026-12-24: "Compass needs to move down so it can be seen", the dark needle
// on the dark bar); on the BMS handheld under its status bar.
private _compassTopU = _rowTopU + MENU_BOX_U + BMS_ROW_GAP_U;
// CENTRE ON ME at the bar's left edge (user, 2026-12-24: "That button could go
// right to the edge"); on the BMS handheld right of the compass.
private _centreLeftU = _leftU + (MENU_BOX_U - BTN_U) / 2;
if (_bms) then {
    // THE BMS HANDHELD WEARS ITS WALKING VIEW'S STATUS BAR (user, 2026-12-24:
    // "I want the bar that is being used in game"; "the only thing that needs
    // to be added ... below that bar, is the center on me, the compass, and
    // the layer"): the status row's cells (tacbft_devices_fnc_overlayStatus),
    // icon and value, equal cells across the top, filled by FUNC(chromeTick).
    private _statusHU = _lineH * BMS_STATUS_K / _uy;
    private _strip = [_leftU, _rowTopU, _widthU - _leftU - _rightU, _statusHU] call _fnc_box;
    [_strip] call _fnc_part;
    [_group, [_strip] call _fnc_in, [_ground # 0, _ground # 1, _ground # 2, 1]] call EFUNC(tacpad,drawFill);
    private _cellW = (_strip # 2) / BMS_STATUS_CELLS;
    private _cells = [];
    for "_i" from 0 to (BMS_STATUS_CELLS - 1) do {
        private _rectIn = [_i * _cellW, 0, _cellW, _strip # 3];
        // Made here: tacpad's drawIcon makes nothing for no picture, and
        // the cell's picture comes later (FUNC(chromeTick); user, 2026-12-24:
        // "all the icons are missing from it").
        private _icon = _display ctrlCreate [QEGVAR(tacpad,icon), -1, _group];
        private _text = [_group, _rectIn, "", _ink, TEXT_BODY, false, "left", false, ""] call EFUNC(tacpad,drawText);
        _icon ctrlShow false;
        _text ctrlShow false;
        _cells pushBack [_icon, _text, _rectIn];
    };
    _live set ["status", [_cells, ""]];
    // Close under the bar (user, 2026-12-24: "can move up a bit. We're
    // wasting a lot of screen space there"; "still too far below"): the row
    // as tall as what is drawn in it - the needle, CENTRE ON ME's icon, the
    // layer box - not the button's whole press box.
    private _rowHU = selectMax [_compassHU, BTN_U * BTN_ICON_K, LIST_ROW_ONE / _uy];
    _ctlMidU = _rowTopU + _statusHU + BMS_ROW_GAP_U + _rowHU / 2;
    _compassTopU = _ctlMidU - _compassHU / 2;
    _centreLeftU = _leftU + _colU + BTN_GAP_U;
} else {
    // THE TOP BAR (user, 2026-12-24, S20 and S23: "put a little gray bar there
    // so all the text is a little highlighted"): one strip on the readout's
    // ground under CENTRE ON ME, the layer, the heading, the battery and the
    // icons, drawn first so they stand on it, each centred on its middle.
    private _bar = [_leftU, _rowTopU, _widthU - _leftU - _rightU, MENU_BOX_U] call _fnc_box;
    [_bar] call _fnc_part;
    [_group, [_bar] call _fnc_in, _boxGround] call EFUNC(tacpad,drawFill);
};

// THE COMPASS (user, 2026-12-24: "just a simple arrow, no big box"; "always
// points north depending on where I turn", tacbft_tacpad_fnc_compass; the
// degrees are in the top bar). A press on it still turns the heading line on
// or off.
[[_leftU - PART_PAD_U, _compassTopU - PART_PAD_U, _colU + 2 * PART_PAD_U, _compassHU + 2 * PART_PAD_U] call _fnc_box] call _fnc_part;
[_group, [(_leftU + (_colU - _compassWU) / 2) * _ux - _ox, _compassTopU * _uy - _oy], _compassLineH] call EFUNC(tacpad,compass);
BTN_COMPASS params ["_compassId", "_compassLabel"];
[[_leftU, _compassTopU, _colU, _compassHU] call _fnc_box, _compassId, _compassLabel] call _fnc_hit;
// ACE, YOUR OWN ACE REPORT (user, 2026-12-24: "put it between the compass and
// the center on all handheld devices, that way Private Joe can click on that
// and do his own ACE report"): MY STATUS. On the BMS handheld between the
// compass and CENTRE ON ME; on the phones, whose compass is under the bar,
// right of CENTRE ON ME.
BTN_ACE params ["_aceId", "_aceLabel"];
private _aceLeftU = _centreLeftU + BTN_U + BTN_GAP_U;
if (_bms) then {
    _aceLeftU = _centreLeftU;
    _centreLeftU = _aceLeftU + BTN_U + BTN_GAP_U;
};
private _centreTopU = _ctlMidU - BTN_U / 2;
[[_aceLeftU - PART_PAD_U, _centreTopU - PART_PAD_U, BTN_U + 2 * PART_PAD_U, BTN_U + 2 * PART_PAD_U] call _fnc_box] call _fnc_part;
[_group, [[_aceLeftU, _centreTopU, BTN_U, BTN_U] call _fnc_box] call _fnc_in, _aceLabel, _barInk, TEXT_BODY, true, "center", false, ""] call EFUNC(tacpad,drawText);
[[_aceLeftU, _centreTopU, BTN_U, BTN_U] call _fnc_box, _aceId, ACE_HELP] call _fnc_hit;
// CENTRE ON ME (see _centreLeftU).
BTN_CENTRE params ["_centreId", "_centreLabel", "_centreTexture"];
[[_centreLeftU - PART_PAD_U, _centreTopU - PART_PAD_U, BTN_U + 2 * PART_PAD_U, BTN_U + 2 * PART_PAD_U] call _fnc_box] call _fnc_part;
[(_centreLeftU + BTN_U / 2) * _ux, _ctlMidU * _uy, BTN_U * BTN_ICON_K, _centreTexture, _barInk] call _fnc_icon;
[[_centreLeftU, _centreTopU, BTN_U, BTN_U] call _fnc_box, _centreId, _centreLabel] call _fnc_hit;
// Right of it the layer drop-down.
private _layerLeftU = (_centreLeftU max _aceLeftU) + BTN_U + EDGE_U;
// Under the line and the compass: the zoom pill, the notifications.
private _ctlBottomU = (_ctlMidU + BTN_U / 2) max (_compassTopU + _compassHU);

// THE ZOOM PILL, OFF BY DEFAULT (user, 2026-12-24: "I don't need the minus and
// plus sign. I want to be able to use the scroll wheel"; "make it a setting
// ... off by default", tacbft_atak_zoomButtons): an outline, + over -, a
// button's height under the bar down the left; on a panel's portrait screen
// right under it. The wheel zooms either way, FUNC(follow) keeps it.
if (ZOOM_BUTTONS_NOW) then {
    private _btnLeftU = _leftU + (_colU - BTN_U) / 2;
    private _btnCx = (_leftU + _colU / 2) * _ux;
    private _pillTopU = ((_rowTopU + MENU_BOX_U) max _ctlBottomU) + ([ZOOM_BELOW_U, BTN_GAP_U] select (_sh > _sw * _uy / _ux));
    private _pill = [_btnLeftU, _pillTopU, BTN_U, 2 * BTN_U] call _fnc_box;
    [_pill] call _fnc_part;
    [_group, [_pill] call _fnc_in, [_ground, BTN_ALPHA] call _fnc_alpha] call EFUNC(tacpad,drawFill);
    [_group, [_pill] call _fnc_in, _ink, RULE_THIN] call EFUNC(tacpad,drawFrame);
    {
        _x params ["_id", "_label", "_texture"];
        private _topU = _pillTopU + _forEachIndex * BTN_U;
        [_btnCx, (_topU + BTN_U / 2) * _uy, BTN_U * BTN_ICON_K, _texture, _ink] call _fnc_icon;
        [[_btnLeftU, _topU, BTN_U, BTN_U] call _fnc_box, _id, _label] call _fnc_hit;
    } forEach BTN_ZOOM;
};

// NO CAMERA DOT (user, 2026-12-24: "Again, big black dot"): the front
// camera's dot drawn at the opening's left edge was that dot.

// ACROSS THE TOP, right to left: MENU on its dark square, then the icons bare.
// Not on the battle management handheld's full screen.
// Where the battery starts; the heading stands left of it.
private _battXU = 0;
if (!_bms) then {
    private _apps = createHashMapFromArray ((APPS + [MENU_ITEM]) apply {[_x # 0, _x]});
    private _menuXU = _widthU - _rightU - MENU_BOX_U;
    private _menuBox = [_menuXU, _rowTopU, MENU_BOX_U, MENU_BOX_U] call _fnc_box;
    private _count = count TOOL_ROW;
    private _rowXU = _menuXU - TOOL_GAP_U - _count * (TOOL_U + TOOL_GAP_U);
    // THE HEADING AND THE BATTERY'S PERCENT AS WIDE AS THEIR WIDEST TEXT at the
    // one text size (user, 2026-12-24, S20: "some of them are not readable" -
    // a fixed width cut them to ".." on the small phones).
    private _fnc_fitU = {((_this getTextWidth [FONT_LABEL_BOLD, _atakFontH]) / TOP_TEXT_FIT_K + TEXT_SIDES) / _ux};
    private _battTextU = (format [BATT_FORMAT, PERCENT, "%"]) call _fnc_fitU;
    private _hdgTextU = (format [TOP_HDG, HDG_WIDEST]) call _fnc_fitU;
    _battXU = _rowXU - TOOL_GAP_U - _battTextU - TOOL_U;
    // The row's part runs from the battery to MENU's right edge.
    [[_battXU - PART_PAD_U, _rowTopU - PART_PAD_U, _menuXU + MENU_BOX_U - _battXU + 2 * PART_PAD_U, MENU_BOX_U + 2 * PART_PAD_U] call _fnc_box] call _fnc_part;
    [_group, [_menuBox] call _fnc_in, _boxGround] call EFUNC(tacpad,drawFill);
    MENU_ITEM params ["_menuId", "_menuLabel", "_menuTexture"];
    [(_menuXU + MENU_BOX_U / 2) * _ux, _rowMidU * _uy, TOOL_U * TOOL_ICON_K, _menuTexture, _barInk] call _fnc_icon;
    [_menuBox, _menuId, _menuLabel] call _fnc_hit;
    {
        (_apps getOrDefault [_x, ["", "", ""]]) params ["_id", "_label", "_texture"];
        private _leftEdgeU = _rowXU + _forEachIndex * (TOOL_U + TOOL_GAP_U);
        [(_leftEdgeU + TOOL_U / 2) * _ux, _rowMidU * _uy, TOOL_U * TOOL_ICON_K, _texture, _barInk] call _fnc_icon;
        if (_id isEqualTo "chat") then {
            // Unread: a dot in the theme's highlight (red is for bad news only).
            private _dot = [(_leftEdgeU + TOOL_U - BADGE_U) * _ux, (_rowMidU - TOOL_U / 2 + BADGE_U) * _uy, BADGE_U / 2 * _ux, _accent] call _fnc_disc;
            _dot ctrlShow false;
            _live set ["badge", _dot];
        };
        [[_leftEdgeU, _rowMidU - TOOL_U / 2, TOOL_U, TOOL_U] call _fnc_box, _id, _label] call _fnc_hit;
    } forEach TOOL_ROW;

    // The battery, left of the icons, shown by FUNC(chromeTick) when the power
    // addon reports a level.
    private _battIcon = [(_battXU + TOOL_U / 2) * _ux, _rowMidU * _uy, TOOL_U * TOOL_ICON_K, BATT_ICON, _barInk] call _fnc_icon;
    private _battText = [_group, [[(_battXU + TOOL_U) * _ux, _rowMidU * _uy - _lineH / 2, _battTextU * _ux, _lineH]] call _fnc_in, "", _barInk, TEXT_BODY, true, "left", false, ""] call EFUNC(tacpad,drawText);
    // THE TEXT ON THE ICONS' LINE (user, 2026-12-24: "The header and the
    // battery percent are not in line with the rest of the icons").
    [_battText, _atakFontH] call EFUNC(tacpad,textAt);
    _battIcon ctrlShow false;
    _battText ctrlShow false;
    _live set ["battery", [_battIcon, _battText]];
    // THE HEADING, left of the battery (user, 2026-12-24: "put the degrees on
    // the top menu bar of all devices"), written by FUNC(chromeTick). The BMS
    // handheld's status bar carries its own heading and battery.
    private _hdgXU = _battXU - TOOL_GAP_U - _hdgTextU;
    [[_hdgXU - PART_PAD_U, _rowTopU - PART_PAD_U, _hdgTextU + 2 * PART_PAD_U, MENU_BOX_U + 2 * PART_PAD_U] call _fnc_box] call _fnc_part;
    private _hdgText = [_group, [[_hdgXU * _ux, _rowMidU * _uy - _lineH / 2, _hdgTextU * _ux, _lineH]] call _fnc_in, "", _barInk, TEXT_BODY, true, "left", false, ""] call EFUNC(tacpad,drawText);
    [_hdgText, _atakFontH] call EFUNC(tacpad,textAt);
    _live set ["heading", _hdgText];
};

// BOTTOM RIGHT, your readout: grid; MSL; speed. NO NAME, NO
// CALLSIGN (user, 2026-12-24: "I don't need you telling me my own name ...
// what squad I'm in"). Left out
// when the screen is too small for it at the one text size, and on the BMS
// handheld: its top bar has it (user, 2026-12-24).
private _padX = READOUT_PAD_U * _ux;
private _padY = READOUT_PAD_U * _uy;
private _boxH = READOUT_LINES * _listLineH + 2 * _padY;
// The readout's width, for the radio chips to stay clear of.
private _readoutWU = 0;
if (!_bms && {_boxH <= READOUT_MAX_K * _sh}) then {
    // ONE FONT ON THE SCREEN, the squad list's bold condensed (user,
    // 2026-12-24: "Why are there six different fonts on one fucking screen?"):
    // the top bar's heading and battery and this readout.
    // AS WIDE AS ITS WORDS (user, 2026-12-24, S20 and S23: "should only be
    // about the size of the green box"; "You also never made the where am I
    // box smaller"): grid, MSL, speed - the heading is in the top bar - in
    // the narrow label face, the widest of the three at the one text size.
    private _wordsW = selectMax [
        (format [READOUT_GRID, [] call EFUNC(devices,overlayGrid)]) getTextWidth [FONT_LABEL_BOLD, _listFontH],
        (format [READOUT_ALT, READOUT_ALT_WIDEST]) getTextWidth [FONT_LABEL_BOLD, _listFontH],
        (format [READOUT_SPD, READOUT_SPD_WIDEST]) getTextWidth [FONT_LABEL_BOLD, _listFontH]
    ];
    private _boxW = (_wordsW / READOUT_FIT_K + 2 * _padX) min (_sw / 2);
    _readoutWU = _boxW / _ux;
    private _box = [_sw - _rightU * _ux - _boxW, _sh - (_tbU + EDGE_U) * _uy - _boxH, _boxW, _boxH];
    [_box] call _fnc_part;
    _box = [_box] call _fnc_in;
    _box params ["_rx", "_ry"];
    // The whole part goes down under a pane (FUNC(chromeTick)), so it takes no press there.
    _live set ["readoutBox", _group];
    [_group, _box, _boxGround] call EFUNC(tacpad,drawFill);
    private _innerW = _boxW - 2 * _padX;
    private _texts = [];
    for "_i" from 0 to (READOUT_LINES - 1) do {
        private _line = [_group, [_rx + _padX, _ry + _padY + _i * _listLineH, _innerW, _listLineH], "", _ink, TEXT_BODY, true, "left", false, ""] call EFUNC(tacpad,drawText);
        [_line, _listFontH, _ry + _padY + (_i + 0.5) * _listLineH] call EFUNC(tacpad,textAt);
        _texts pushBack _line;
    };
    _live set ["readout", _texts];
};

// THE RADIO CHIPS, bottom centre (owner, 2026-12-24), drawn by
// tacbft_devices_fnc_tabletNets (FUNC(chromeTick)): with TFAR or ACRE only,
// a chip a radio - SR over LR, radio 1 over radio 2 - each its channel and
// transmit-risk bar, the second only with a second radio; F1 / F2 and F3 / F4
// step them (FUNC(radioStep)). Centred, NET_CHIP_U wide, NET_CHIP_ROWS
// chips high, clear of the readout. Not on the handheld's full screen: its
// F1-F4 are app keys.
if (!_bms && {!isNil QEFUNC(devices,tabletNets)}) then {
    // NEVER SHRUNK (user, 2026-12-24: "Radio chip is shrunk so it's
    // unreadable"): its own width, centred, moved left of the readout where
    // they would meet.
    // WALKING, smaller and at the bottom (user, 2026-12-24: "in walking mode,
    // the chips cover the entire fucking screen. Lower them to the bottom"):
    // rows as tall as the chips' own text (_atakFontH), not the suite's.
    private _netsW = NET_CHIP_U * _ux;
    private _netsH = ((NETS_ROW_U * _uy) max ([_atakFontH, _lineH] select _interactive) * ROW_MIN_LINES) * NET_CHIP_ROWS;
    private _netsX = (((_sw - _netsW) / 2) min (_sw - (_rightU + _readoutWU + EDGE_U) * _ux - _netsW)) max (_leftU * _ux);
    private _netsY = [_sh - _netsH, _sh - (_tbU + EDGE_U) * _uy - _netsH] select _interactive;
    if (_netsW > 0) then {
        [[_netsX, _netsY, _netsW, _netsH]] call _fnc_part;
        private _nets = _group;
        _live set ["nets", [_nets, createHashMap]];
    };
};

// THE LAYER DROP-DOWN (tacbft_draw_fnc_layerDrop; user, 2026-12-24: "a drop
// down on screen to pick your layer"): in the bar, right of CENTRE ON ME.
// THE NUMBER KEY (tacbft_bft_fnc_drawMemberKey) and the POINT box stand at
// the left edge (user, 2026-12-24: arrows left).
_display setVariable [QEGVAR(bft,memberKeyLeft), _sx + _leftU * _ux];
if (_interactive && {!isNil QEFUNC(draw,layerDrop)}) then {
    [_display, [_sx + _layerLeftU * _ux, _sy + _ctlMidU * _uy - LIST_ROW_ONE / 2]] call EFUNC(draw,layerDrop);
};

// Notifications pop up right of the buttons and under the icons.
private _notifyX = (_leftU + _colU + EDGE_U) * _ux;
private _notifyY = (((_rowTopU + MENU_BOX_U) max _ctlBottomU) + EDGE_U) * _uy;
[_sx + _notifyX, _sy + _notifyY, (_sw - _notifyX - _rightU * _ux) max 0, (_sh - _notifyY - (_tbU + EDGE_U) * _uy) max 0]
