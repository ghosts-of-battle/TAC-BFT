#include "script_component.hpp"
/*
 * Author: YonV
 * Fills the key labels FUNC(hintPlace) laid with what each key does now
 * (FUNC(hintWords)); a key with no word hides its label. Only redrawn when the
 * words change.
 *
 * On the tablet's strip: centred by its key, wrapped between words only
 * (FUNC(hintFit)), not bold (user, 2026-12-13); LEFT / RIGHT have the app's name
 * under their words in the light cut. The open app or tool is filled in; one with an alert is
 * filled in the accent. On the small devices one line beside the key: an answer
 * the screen offers is bold, the rest dim.
 *
 * UNDER EVERY ARROW, ON THE FRAME, THE KEY THAT PRESSES IT (FUNC(hintPlace)'s
 * legends), as the player has it bound, the whole of it on one line, never
 * wrapped (user, 2026-12-24): the modifiers shortened to C / A / an up arrow
 * for Shift when it is wider than its room, smaller only when even that is.
 * Not in the screen ("I did not want hints"). Lit green on a night frame, as
 * the keys' own legends (tools/gen_devices.py KEY_GLOW).
 *
 * ICON, WORDS AND ICON or WORDS (tacbft_devices_keyLabels, user 2026-12-24,
 * default ICON): the icon a label carries (FUNC(keyIcon)) stands for its words,
 * goes over them on the strip and before them on a small device; a label with
 * no icon stays words.
 *
 * Arguments:
 * 0: The device's display <DISPLAY>
 * 1: Key name -> [word, HINT_PLAIN / HINT_OPEN / HINT_ALERT, line under it, icon, icon under it] (FUNC(hintWords)) <HASHMAP>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_display, [true] call tacbft_devices_fnc_hintWords] call tacbft_devices_fnc_hintDraw
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]], ["_words", createHashMap, [createHashMap]]];
if (isNull _display) exitWith {};

private _ctrls = _display getVariable [QGVAR(hintCtrls), createHashMap];
private _bar = ["bar"] call EFUNC(tacpad,theme);
private _ink = ["barText"] call EFUNC(tacpad,theme);
// A side panel's page keeps the labels in a column on the key edge
// ([x, w], [] for none; FUNC(sideDraw)).
private _column = _display getVariable [QGVAR(hintColumn), []];
private _style = GVAR(keyLabels);
// The arrows' keys as bound now, for the frame's legends: a rebind redraws.
private _binds = createHashMap;
private _legends = _display getVariable [QGVAR(keyLegends), []];
// The map panel of two flight panels: its own keys, Alt + F1-F4 by default
// (KEY_PANEL_ARROWS; user, 2026-12-24: "You have them listed both as ... F5,
// F6, F7").
private _panel = (_display getVariable [QGVAR(role), ""]) isEqualTo PAIR_ROLE_EXT;
{
    private _name = _x select 0;
    private _action = format ["%1_%2", QGVAR(button), toLower _name];
    if (_panel) then {
        private _at = KEY_PANEL_ARROWS findIf {(toLower (_x # 0)) isEqualTo toLower (PANEL_KEY_PREFIX + _name)};
        if (_at >= 0) then {_action = format ["%1_%2", QGVAR(button), (KEY_PANEL_ARROWS # _at) # 0]};
    };
    _binds set [_name, [_action, true] call FUNC(keyLabel)];
} forEach _legends;
private _dark = switch (GVAR(frameLight)) do {
    case FRAME_LIGHT_DAY: {false};
    case FRAME_LIGHT_NIGHT: {true};
    default {sunOrMoon < FRAME_NIGHT_SUN};
};
private _shown = [_bar, _ink, _style, _column, _binds, _dark, count _legends];
{
    _shown pushBack [_x, _words getOrDefault [_x, ["", HINT_PLAIN]]];
} forEach (keys _ctrls);
if (_shown isEqualTo (_display getVariable [QGVAR(hintShown), []])) exitWith {};
_display setVariable [QGVAR(hintShown), _shown];

private _accent = ["accent"] call EFUNC(tacpad,theme);
// Words, the icon, or both (tacbft_devices_keyLabels): a label with no icon
// keeps its words.
// An arrow's key in one line no wider than the room: [text, width, size].
private _fnc_key = {
    params ["_name", "_room", "_font", "_size", "_colour"];
    (_binds getOrDefault [_name, [[], KEY_LABEL_NONE]]) params ["_mods", "_key"];
    private _plain = (_mods + [_key]) joinString "+";
    private _wide = _plain getTextWidth [_font, _size];
    private _text = [_plain] call EFUNC(tacpad,xmlSafe);
    if (_wide > _room && _mods isNotEqualTo []) then {
        private _arrowW = _size / pixelH * pixelW;
        private _short = "";
        _wide = 0;
        {
            if (_x isEqualTo "SHIFT") then {
                _short = _short + format ["<img image='%1' color='%2'/>", PAGE_ARROW_TEX, _colour];
                _wide = _wide + _arrowW;
            } else {
                _short = _short + (_x select [0, 1]);
                _wide = _wide + ((_x select [0, 1]) getTextWidth [_font, _size]);
            };
        } forEach _mods;
        _text = _short + "+" + ([_key] call EFUNC(tacpad,xmlSafe));
        _wide = _wide + (("+" + _key) getTextWidth [_font, _size]);
    };
    [_text, _wide min _room, _size * ((_room / (_wide max pixelW)) min 1)]
};
private _fnc_pick = {
    params ["_word", "_icon"];
    private _hasIcon = _icon isNotEqualTo "" && _style isNotEqualTo KEY_STYLE_WORDS;
    [[_word, ""] select (_hasIcon && _style isEqualTo KEY_STYLE_ICON), ["", _icon] select _hasIcon]
};
{
    _y params ["_ctrl", "_align", "_back", "_button", "_rect", "_textH", ["_pic", controlNull]];
    (_words getOrDefault [_x, ["", HINT_PLAIN]]) params ["_word", "_state", ["_under", ""], ["_icon", ""], ["_underIcon", ""]];
    private _on = _word isNotEqualTo "";
    _ctrl ctrlShow _on;
    ([_word, _icon] call _fnc_pick) params ["_text", "_image"];
    if (isNull _back) then {
        if (!_on) then {continue};
        private _pos = [_rect, [_column param [0, 0], _rect # 1, _column param [1, 0], _rect # 3]] select (_column isNotEqualTo []);
        _ctrl ctrlSetPosition _pos;
        // Smaller only when the line is wider than its box.
        private _face = [FONT_LABEL, FONT_LABEL_BOLD] select (_state isEqualTo HINT_OPEN);
        private _colour = [HTML_DIM, HTML_TEXT] select (_state isEqualTo HINT_OPEN);
        private _iconW = [0, _textH / pixelH * pixelW * (1 + KEY_ICON_GAP_K)] select (_image isNotEqualTo "");
        private _wide = _iconW + ([0, _text getTextWidth [_face, _textH]] select (_text isNotEqualTo ""));
        _ctrl ctrlSetFontHeight (_textH * ((_pos # 2 * HINT_FIT_K / (_wide max pixelW)) min 1));
        // THE BAR IS AS WIDE AS ITS WORDS (user, 2026-12-24: "a huge bar ...
        // not usable"), kept to the key's side of its box.
        private _fitW = (_wide / HINT_FIT_K) min (_pos # 2);
        _pos = +_pos;
        _pos set [0, switch (_align) do {
            case "left": {_pos # 0};
            case "center": {(_pos # 0) + ((_pos # 2) - _fitW) / 2};
            default {(_pos # 0) + (_pos # 2) - _fitW};
        }];
        _pos set [2, _fitW];
        _ctrl ctrlSetPosition _pos;
        _ctrl ctrlCommit 0;
        private _img = ["", format ["<img image='%1' color='%2'/>", _image, _colour]] select (_image isNotEqualTo "");
        private _gap = ["", " "] select (_image isNotEqualTo "" && _text isNotEqualTo "");
        _ctrl ctrlSetStructuredText parseText format ["<t align='%1' color='%2' font='%3'>%4%5%6</t>",
            _align, _colour, _face, _img, _gap, [_text] call EFUNC(tacpad,xmlSafe)];
        continue;
    };
    // The strip.
    _back ctrlShow (_on && _state isNotEqualTo HINT_PLAIN);
    _button ctrlShow _on;
    _pic ctrlShow false;
    // What the key does, after a rest of the mouse on it (user, 2026-12-24:
    // "same with the icons").
    if (_on) then {[_button, format [HINT_HELP_FORMAT, _x, toUpper _word]] call EFUNC(tacpad,hoverHelp)};
    if (!_on) then {continue};
    private _fill = +([_bar, _ink, _accent] select _state);
    _fill set [3, 1];
    _back ctrlSetBackgroundColor _fill;
    _rect params ["_cx", "_cy", "_cw", "_ch"];
    private _colour = ([_ink, _bar, _bar] select _state) call BIS_fnc_colorRGBAtoHTML;
    // The key's line, then the line under it (LEFT / RIGHT: the app it goes
    // to), each as an icon, words or both, stacked and centred in the cell.
    private _parts = [];
    private _high = 0;
    private _fnc_img = {
        params ["_path", "_h"];
        // NO WIDER THAN THE CELL (user, 2026-12-24: "Icons are cut up. They're
        // not full icons"): a square icon as tall as the cell allowed ran past a
        // narrow strip's sides.
        _h = _h min (_cw * HINT_FIT_K * pixelH / pixelW);
        _parts pushBack format ["<t align='center'><img image='%1' color='%2' size='%3'/></t>", _path, _colour, _h / _textH];
        _high = _high + _h;
    };
    private _fnc_words = {
        params ["_line", "_h", "_from", "_font"];
        ([toUpper _line, _cw * HINT_FIT_K, _h, _from] call FUNC(hintFit)) params ["_lines", "_size"];
        _parts pushBack format ["<t align='center' color='%1' font='%2' size='%3'>%4</t>",
            _colour, _font, _size / _textH, (_lines apply {[_x] call EFUNC(tacpad,xmlSafe)}) joinString "<br/>"];
        _high = _high + count _lines * _size;
        _size
    };
    private _mainH = _ch * ([1, HINT_WORD_SHARE] select (_under isNotEqualTo ""));
    private _iconMax = _textH * KEY_ICON_TEXT_MAX;
    private _size = _textH;
    // THE KEY'S ICON IS A PICTURE, centred on the key, not an image in a line
    // of text: text sets an image on its line's foot, so it sat under the key's
    // middle on every tablet (user, 2026-12-24: "the icons are not centered on
    // the F keys. They need to be centered").
    private _iconH = 0;
    if (_image isNotEqualTo "") then {
        _iconH = ((_mainH * ([KEY_ICON_ALONE_K, KEY_ICON_WITH_K] select (_text isNotEqualTo ""))) min _iconMax) min (_cw * HINT_FIT_K * pixelH / pixelW);
        _high = _iconH;
    };
    if (_text isNotEqualTo "") then {
        _size = [_text, _mainH - _high, _textH, MAP_FIRST_HINT_FONT] call _fnc_words;
    };
    if (_under isNotEqualTo "") then {
        ([_under, _underIcon] call _fnc_pick) params ["_underText", "_underImage"];
        private _left = _ch - _high;
        if (_underImage isNotEqualTo "") then {
            [_underImage, (_left * ([KEY_ICON_UNDER_K, KEY_ICON_WITH_K] select (_underText isNotEqualTo ""))) min _size] call _fnc_img;
        };
        if (_underText isNotEqualTo "") then {
            [_underText, _ch - _high, _size, MAP_FIRST_UNDER_FONT] call _fnc_words;
        };
    };
    // The words, laid out in the whole cell and measured as they really stand.
    private _wordsH = 0;
    private _structured = parseText (_parts joinString "<br/>");
    if (_parts isNotEqualTo []) then {
        _ctrl ctrlSetPosition [_cx, _cy, _cw, _ch];
        _ctrl ctrlSetFontHeight _textH;
        _ctrl ctrlCommit 0;
        _ctrl ctrlSetStructuredText _structured;
        _wordsH = ctrlTextHeight _ctrl;
    };
    // TALLER THAN THE CELL, ALL OF IT SHRUNK TO FIT (user, 2026-12-24: "F8
    // should be MORE. The number is being cut off"): the words' sizes are
    // shares of the control's font height, so one smaller font height shrinks
    // them together, and the icon by the same share.
    private _room = _ch * HINT_FIT_K;
    if (_iconH + _wordsH > _room) then {
        private _k = _room / (_iconH + _wordsH);
        _iconH = _iconH * _k;
        if (_parts isNotEqualTo []) then {
            _ctrl ctrlSetFontHeight (_textH * _k);
            _ctrl ctrlCommit 0;
            _ctrl ctrlSetStructuredText _structured;
            _wordsH = ctrlTextHeight _ctrl;
        };
    };
    // The icon, then the words under it, the two centred on the key together.
    private _top = _cy + (_ch - _iconH - _wordsH) / 2;
    if (_iconH > 0 && {!isNull _pic}) then {
        private _iconW = _iconH * pixelW / pixelH;
        _pic ctrlSetText _image;
        _pic ctrlSetTextColor ([_ink, _bar, _bar] select _state);
        _pic ctrlSetPosition [_cx + (_cw - _iconW) / 2, _top, _iconW, _iconH];
        _pic ctrlCommit 0;
        _pic ctrlShow true;
    };
    _ctrl ctrlShow (_parts isNotEqualTo []);
    _ctrl ctrlSetPosition [_cx, _top + _iconH, _cw, _wordsH min _ch];
    _ctrl ctrlCommit 0;
} forEach _ctrls;

// The arrows' bound keys on the frame (FUNC(hintPlace)).
private _legendColour = [HTML_TEXT, KEY_LEGEND_NIGHT] select _dark;
{
    _x params ["_name", "_ctrl", "_bandW", "_legendH"];
    ([_name, _bandW * HINT_FIT_K, FONT_LABEL_BOLD, _legendH, _legendColour] call _fnc_key) params ["_keyText", "", "_keySize"];
    _ctrl ctrlSetStructuredText parseText format ["<t align='center' color='%1' font='%2' size='%3'>%4</t>",
        _legendColour, FONT_LABEL_BOLD, _keySize / _legendH, _keyText];
} forEach _legends;
