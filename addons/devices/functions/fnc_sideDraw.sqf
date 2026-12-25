#include "script_component.hpp"
/*
 * Author: YonV
 * Draws one side panel's app page in layout A (owner, 2026-12-23: "the side
 * devices need a completely different layout for apps, you can not take the
 * phone layout and make it fit"; design board A, LIST). Top to bottom in the
 * room between the status row and the radio chips:
 *
 *     header   the page's name in bold, its qualifier dim, its count at the
 *              right - one line on a lifted band
 *     big      (the pick in full, DEEPER on two devices) what it is, its title, its
 *              value in its colour - three lines, the one text size
 *     arrow    a page with one (the NAV page), turned
 *     rows     full width: an item two lines (title and what stands right of
 *              it, then a dim second line), a label / value pair one line, a
 *              section's name one dim line; a rule under each; the picked row
 *              outlined; the list scrolls to keep the pick in sight
 *     foot     one dim line: the Shift keys (on two devices the app panel's keys)
 *
 * The key labels keep a column of their own on the key edge while they are on
 * (SIDE_KEYS_U; FUNC(hintDraw) puts them in it). ONE TEXT SIZE: words wider
 * than their room are cut with "...", never set smaller. Nothing is drawn
 * under the rows: the screen's ground shows (the map is hidden while a page
 * shows, FUNC(overlayMap)).
 *
 * The controls are made on first use and kept on the display; set only when
 * what the page shows changed. An empty screen deletes them.
 *
 * Arguments:
 * 0: The walking view <DISPLAY>
 * 1: The page's room [x, y, w, h] <ARRAY>
 * 2: Its rows (FUNC(overlayRows)) <HASHMAP>
 * 3: The screen <HASHMAP>, empty to clear:
 *    "head"   [name, qualifier, count] plain text <ARRAY>
 *    "headText" the header as structured text, in place of head <STRING>
 *    "big"    [what, title, value, value RGBA or []] <ARRAY>
 *    "arrow"  the arrow's turn 0-360, -1 for none <NUMBER>
 *    "rows"   rows, SIDE_ROW_* (script_component.hpp) <ARRAY>
 *    "pick"   the picked row, -1 for none <NUMBER>
 *    "first"  the first row shown when nothing is picked <NUMBER>
 *    "foot"   plain text, "" for none <STRING>
 * 4: The key edge to keep the key labels' column on, "" for none <STRING>
 *
 * Return Value:
 * [first row shown, rows shown] <ARRAY>
 *
 * Example:
 * [_display, _area, _rows, _screen, "right"] call tacbft_devices_fnc_sideDraw
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]], ["_area", [0, 0, 0, 0], [[]], 4], ["_rows", createHashMap, [createHashMap]], ["_screen", createHashMap, [createHashMap]], ["_keyEdge", "", [""]]];

if (isNull _display) exitWith {[0, 0]};
private _ctrls = _display getVariable [QGVAR(sideCtrls), []];
if (count _screen isEqualTo 0) exitWith {
    {ctrlDelete _x} forEach _ctrls;
    _display setVariable [QGVAR(sideCtrls), []];
    _display setVariable [QGVAR(sideShown), []];
    _display setVariable [QGVAR(hintColumn), []];
    [0, 0]
};

([] call EFUNC(tacpad,theme)) params ["_ground", "_ink"];
private _textH = _rows getOrDefault ["textH", 0];
private _head = _screen getOrDefault ["head", ["", "", ""]];
private _headText = _screen getOrDefault ["headText", ""];
private _big = _screen getOrDefault ["big", []];
private _turn = _screen getOrDefault ["arrow", PAGE_ARROW_NONE];
private _list = _screen getOrDefault ["rows", []];
private _pick = _screen getOrDefault ["pick", -1];
private _firstAsked = _screen getOrDefault ["first", 0];
private _foot = _screen getOrDefault ["foot", ""];
private _accent = [] call FUNC(mfAccent);

// The content column, the key labels' column off the key edge.
_area params ["_ax", "_ay", "_aw", "_ah"];
private _keysW = [0, SIDE_KEYS_U * (_rows getOrDefault ["unitW", 0])] select (_keyEdge in EDGES);
private _cx = _ax + ([0, _keysW] select (_keyEdge isEqualTo (EDGES # 0)));
private _cw = _aw - _keysW;
_display setVariable [QGVAR(hintColumn), [[], [[_ax + _aw - _keysW, _ax] select (_keyEdge isEqualTo (EDGES # 0)), _keysW]] select (_keysW > 0)];

private _padY = _textH * TABLE_PAD_K;
private _padX = _padY * pixelW / pixelH;
private _lineH = _textH * TABLE_LINE_K;
private _oneH = _lineH + 2 * _padY;
private _twoH = 2 * _lineH + 2 * _padY;
// A LABEL / VALUE PAIR IS ONE LINE, NEARLY NO AIR (user, 2026-12-24: "I want to
// get a whole 9-line medevac request on one page").
// The head, the pick in full and a section's name the same (user, 2026-12-24:
// "The thread line, that could be a little bit narrower, and the space
// between replies and newest").
private _tightPadY = _padY * SIDE_PAIR_PAD_K;
private _pairH = _lineH + 2 * _tightPadY;
private _fnc_rowH = {
    params ["_row"];
    switch (_row param [0, ""]) do {
        case SIDE_ROW_ITEM: {_twoH};
        case SIDE_ROW_PAIR: {_pairH};
        case SIDE_ROW_HEAD: {_pairH};
        case SIDE_ROW_RICH: {[_oneH, _twoH] select (((_row param [3, ""]) + (_row param [4, ""])) isNotEqualTo "")};
        default {_oneH};
    }
};

// What stands above the rows, and the foot under them.
private _headH = _pairH;
private _bigH = [0, 3 * _lineH + 2 * _tightPadY] select (_big isNotEqualTo []);
private _arrowH = 0;
if (_turn >= 0) then {
    _arrowH = ((_ah - _headH) * PAGE_ARROW_K) min (_cw * PAGE_ARROW_W_K * pixelH / pixelW);
};
private _footH = [0, _oneH] select (_foot isNotEqualTo "");
private _bodyY = _ay + _headH + _bigH + _arrowH;
private _bodyH = (_ah - _headH - _bigH - _arrowH - _footH) max 0;

// THE PICK STAYS IN SIGHT: the first row moves down until the rows from it to
// the pick fit. Nothing picked: the first row asked for.
private _count = count _list;
private _first = 0;
if (_pick >= 0 && _pick < _count) then {
    private _fnc_span = {
        params ["_from"];
        private _sum = 0;
        for "_i" from _from to _pick do {_sum = _sum + ([_list select _i] call _fnc_rowH)};
        _sum
    };
    while {_first < _pick && {([_first] call _fnc_span) > _bodyH}} do {_first = _first + 1};
} else {
    _first = (_firstAsked max 0) min ((_count - 1) max 0);
};
private _shownRows = [];
private _used = 0;
for "_i" from _first to (_count - 1) do {
    private _h = [_list select _i] call _fnc_rowH;
    if (_used + _h > _bodyH) exitWith {};
    _shownRows pushBack [_i, _bodyY + _used, _h];
    _used = _used + _h;
};

private _shown = [_area, _keyEdge, _head, _headText, _big, _turn, _list, _pick, _first, _foot, _ground, _ink, _textH, GVAR(overlayOpacity)];
if (_shown isEqualTo (_display getVariable [QGVAR(sideShown), []]) && {(_ctrls findIf {isNull _x}) < 0}) exitWith {[_first, count _shownRows]};
_display setVariable [QGVAR(sideShown), _shown];

// The controls: header band, header, big, arrow, foot rule, foot, then four a
// row (outline, its inside, the words, the rule under it).
private _fixed = 6;
private _need = _fixed + 4 * count _shownRows;
if ((_ctrls findIf {isNull _x}) >= 0) then {
    {ctrlDelete _x} forEach _ctrls;
    _ctrls = [];
};
private _types = ["RscText", "RscStructuredText", "RscStructuredText", "RscPicture", "RscText", "RscStructuredText"];
while {count _ctrls < _need} do {
    private _at = count _ctrls;
    private _type = if (_at < _fixed) then {_types select _at} else {["RscText", "RscText", "RscStructuredText", "RscText"] select ((_at - _fixed) mod 4)};
    _ctrls pushBack (_display ctrlCreate [_type, -1]);
};
_display setVariable [QGVAR(sideCtrls), _ctrls];

private _fade = 1 - (GVAR(overlayOpacity) max 0 min 1);
private _dim = [_ink # 0, _ink # 1, _ink # 2, OVERLAY_DIM_ALPHA];
// The header's band and the picked row's inside: the ground lifted toward the ink.
private _lift = [0, 1, 2] apply {(_ground # _x) + ((_ink # _x) - (_ground # _x)) * SIDE_HEAD_ALPHA};
_lift pushBack 1;
private _rule = [_ink # 0, _ink # 1, _ink # 2, TABLE_RULE_ALPHA];
private _clear = [0, 0, 0, 0];
private _fnc_hex = {[_this] call EFUNC(tacpad,hexOf)};
private _fnc_safe = {[_this] call EFUNC(tacpad,xmlSafe)};
private _innerW = _cw - 2 * _padX;
private _gapW = _textH * SIDE_WORD_GAP_K * pixelW / pixelH;
// Plain words cut to a width, "..." on the end; never set smaller.
private _fnc_fit = {
    params ["_text", "_font", "_room"];
    if (_text isEqualTo "" || {(_text getTextWidth [_font, _textH]) <= _room}) exitWith {_text};
    private _cut = count _text;
    while {_cut > 0 && {((_text select [0, _cut]) + SIDE_CLIP_MORE) getTextWidth [_font, _textH] > _room}} do {_cut = _cut - 1};
    (_text select [0, _cut]) + SIDE_CLIP_MORE
};
// A line of left and right words, the right ones whole, the left cut to the rest.
private _fnc_line = {
    params ["_left", "_leftFont", "_leftColour", "_right", "_rightFont", "_rightColour"];
    private _rightW = [0, (_right getTextWidth [_rightFont, _textH]) + _gapW] select (_right isNotEqualTo "");
    private _rightFit = [_right, _rightFont, _innerW * (1 - SIDE_PAIR_LABEL_K)] call _fnc_fit;
    private _leftFit = [_left, _leftFont, (_innerW - (_rightW min (_innerW * (1 - SIDE_PAIR_LABEL_K)))) max 0] call _fnc_fit;
    format ["<t align='left' font='%1' color='%2'>%3</t><t align='right' font='%4' color='%5'>%6</t>",
        _leftFont, _leftColour call _fnc_hex, _leftFit call _fnc_safe,
        _rightFont, _rightColour call _fnc_hex, _rightFit call _fnc_safe]
};

// --- header -----------------------------------------------------------------
_ctrls params ["_headBack", "_headCtrl", "_bigCtrl", "_arrow", "_footRule", "_footCtrl"];
_headBack ctrlSetPosition [_cx, _ay, _cw, _headH];
_headBack ctrlSetBackgroundColor _lift;
_headBack ctrlShow true;
_headCtrl ctrlSetPosition [_cx + _padX, _ay + _tightPadY, _innerW, _lineH];
_headCtrl ctrlSetFontHeight _textH;
_headCtrl ctrlSetBackgroundColor _clear;
if (_headText isEqualTo "") then {
    _head params [["_name", "", [""]], ["_qualifier", "", [""]], ["_tally", "", [""]]];
    private _tallyW = [0, (_tally getTextWidth [FONT_MONO, _textH]) + _gapW] select (_tally isNotEqualTo "");
    private _nameFit = [_name, FONT_LABEL_BOLD, _innerW - _tallyW] call _fnc_fit;
    private _qualRoom = _innerW - _tallyW - (_nameFit getTextWidth [FONT_LABEL_BOLD, _textH]) - _gapW;
    private _qualFit = [["", _qualifier] select (_qualRoom > 0), FONT_LABEL, _qualRoom max 0] call _fnc_fit;
    _headText = format ["<t align='left' font='%1' color='%2'>%3</t><t align='left' font='%4' color='%5'>%6%7</t><t align='right' font='%8' color='%5'>%9</t>",
        FONT_LABEL_BOLD, _ink call _fnc_hex, _nameFit call _fnc_safe,
        FONT_LABEL, _dim call _fnc_hex, ["", "  "] select (_qualFit isNotEqualTo ""), _qualFit call _fnc_safe,
        FONT_MONO, _tally call _fnc_safe];
};
_headCtrl ctrlSetStructuredText parseText _headText;
_headCtrl ctrlShow true;

// --- the pick in full --------------------------------------------------------
_bigCtrl ctrlShow (_big isNotEqualTo []);
if (_big isNotEqualTo []) then {
    _big params [["_what", "", [""]], ["_title", "", [""]], ["_value", "", [""]], ["_colour", [], [[]]]];
    if (_colour isEqualTo []) then {_colour = _ink};
    _bigCtrl ctrlSetPosition [_cx + _padX, _ay + _headH + _tightPadY, _innerW, 3 * _lineH];
    _bigCtrl ctrlSetFontHeight _textH;
    _bigCtrl ctrlSetBackgroundColor _clear;
    _bigCtrl ctrlSetStructuredText parseText format [
        "<t align='left' font='%1' color='%2'>%3</t><br/><t align='left' font='%4' color='%5'>%6</t><br/><t align='left' font='%7' color='%8'>%9</t>",
        FONT_LABEL, _dim call _fnc_hex, ([_what, FONT_LABEL, _innerW] call _fnc_fit) call _fnc_safe,
        FONT_LABEL_BOLD, _ink call _fnc_hex, ([_title, FONT_LABEL_BOLD, _innerW] call _fnc_fit) call _fnc_safe,
        FONT_MONO_BOLD, _colour call _fnc_hex, ([_value, FONT_MONO_BOLD, _innerW] call _fnc_fit) call _fnc_safe];
};

// --- the arrow ---------------------------------------------------------------
_arrow ctrlShow (_turn >= 0);
if (_turn >= 0) then {
    private _arrowW = _arrowH * pixelW / pixelH;
    _arrow ctrlSetText PAGE_ARROW_TEX;
    _arrow ctrlSetTextColor _accent;
    _arrow ctrlSetPosition [_cx + (_cw - _arrowW) / 2, _ay + _headH + _bigH, _arrowW, _arrowH];
    _arrow ctrlSetAngle [_turn, PAGE_ARROW_CENTRE, PAGE_ARROW_CENTRE];
};

// --- foot --------------------------------------------------------------------
{_x ctrlShow (_foot isNotEqualTo "")} forEach [_footRule, _footCtrl];
if (_foot isNotEqualTo "") then {
    private _footY = _ay + _ah - _footH;
    _footRule ctrlSetPosition [_cx, _footY, _cw, RULE_THIN * pixelH];
    _footRule ctrlSetBackgroundColor _rule;
    _footCtrl ctrlSetPosition [_cx + _padX, _footY + _padY, _innerW, _lineH];
    _footCtrl ctrlSetFontHeight _textH;
    _footCtrl ctrlSetBackgroundColor _clear;
    _footCtrl ctrlSetStructuredText parseText format ["<t align='left' font='%1' color='%2'>%3</t>",
        FONT_LABEL, _dim call _fnc_hex, ([_foot, FONT_LABEL, _innerW] call _fnc_fit) call _fnc_safe];
};

// --- rows --------------------------------------------------------------------
private _edgeW = SIDE_PICK_PX * pixelW;
private _edgeH = SIDE_PICK_PX * pixelH;
{
    _x params ["_index", "_y0", "_h"];
    private _base = _fixed + 4 * _forEachIndex;
    private _edge = _ctrls select _base;
    private _inside = _ctrls select (_base + 1);
    private _words = _ctrls select (_base + 2);
    private _under = _ctrls select (_base + 3);
    private _row = _list select _index;
    private _picked = _index isEqualTo _pick;
    _edge ctrlSetPosition [_cx, _y0, _cw, _h];
    _edge ctrlSetBackgroundColor _ink;
    _edge ctrlShow _picked;
    _inside ctrlSetPosition [_cx + _edgeW, _y0 + _edgeH, _cw - 2 * _edgeW, _h - 2 * _edgeH];
    _inside ctrlSetBackgroundColor _lift;
    _inside ctrlShow _picked;
    _under ctrlSetPosition [_cx, _y0 + _h - RULE_THIN * pixelH, _cw, RULE_THIN * pixelH];
    _under ctrlSetBackgroundColor _rule;
    _under ctrlShow !_picked;
    private _rowPadY = [_padY, (_h - _lineH) / 2] select ((_row param [0, ""]) in [SIDE_ROW_PAIR, SIDE_ROW_HEAD]);
    _words ctrlSetPosition [_cx + _padX, _y0 + _rowPadY, _innerW, _h - 2 * _rowPadY];
    _words ctrlSetFontHeight _textH;
    _words ctrlSetBackgroundColor _clear;
    private _text = switch (_row param [0, ""]) do {
        case SIDE_ROW_ITEM: {
            _row params ["", ["_title", "", [""]], ["_right", "", [""]], ["_sub", "", [""]], ["_subRight", "", [""]], ["_rightColour", [], [[]]], ["_dimmed", false, [false]], ["_bold", false, [false]]];
            if (_rightColour isEqualTo []) then {_rightColour = _ink};
            private _titleColour = [_ink, _dim] select (_dimmed && !_picked);
            ([_title, [FONT_LABEL, FONT_LABEL_BOLD] select (_bold || _picked), _titleColour, _right, FONT_LABEL_BOLD, _rightColour] call _fnc_line)
                + "<br/>" + ([_sub, FONT_MONO, _dim, _subRight, FONT_LABEL, _dim] call _fnc_line)
        };
        case SIDE_ROW_RICH: {
            _row params ["", ["_l1", "", [""]], ["_r1", "", [""]], ["_l2", "", [""]], ["_r2", "", [""]]];
            private _out = format ["<t align='left'>%1</t><t align='right'>%2</t>", _l1, _r1];
            if ((_l2 + _r2) isNotEqualTo "") then {_out = _out + format ["<br/><t align='left'>%1</t><t align='right'>%2</t>", _l2, _r2]};
            _out
        };
        case SIDE_ROW_PAIR: {
            // The value's colour, and the label's (the word FUEL's, user 2026-12-24).
            _row params ["", ["_label", "", [""]], ["_value", "", [""]], ["_colour", [], [[]]], ["_labelColour", [], [[]]]];
            if (_colour isEqualTo []) then {_colour = _ink};
            if (_labelColour isEqualTo []) then {_labelColour = _dim};
            [_label, FONT_LABEL, _labelColour, _value, FONT_LABEL_BOLD, _colour] call _fnc_line
        };
        case SIDE_ROW_HEAD: {
            format ["<t align='left' font='%1' color='%2'>%3</t>", FONT_LABEL_BOLD, _dim call _fnc_hex,
                ([_row param [1, ""], FONT_LABEL_BOLD, _innerW] call _fnc_fit) call _fnc_safe]
        };
        default {format ["<t align='left'>%1</t>", _row param [1, ""]]};
    };
    _words ctrlSetStructuredText parseText _text;
    _words ctrlShow true;
} forEach _shownRows;
// Rows not shown this time.
for "_i" from (_fixed + 4 * count _shownRows) to (count _ctrls - 1) do {
    (_ctrls select _i) ctrlShow false;
};

{
    _x ctrlSetFade _fade;
    _x ctrlCommit 0;
} forEach _ctrls;

[_first, count _shownRows]
