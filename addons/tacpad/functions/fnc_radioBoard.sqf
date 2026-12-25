#include "script_component.hpp"
/*
 * Author: YonV
 * The RADIO app for TFAR and ACRE (docs/new/DESIGN_OS.md 7.0b): every radio
 * carried with its settings on one screen, the SETUP list over them -
 *
 *     SETUP    [ SQUAD 1                  v ]  [LOAD] [DELETE]
 *              [ a name                     ]  [    SAVE     ]
 *     SR  AN/PRC-152                                   ON
 *     [1 SQD 1] [2 FT A] [3 FT B] ... a button per channel
 *     152.000 MHz                     [        ]  [SET]
 *     CHANNEL  [-] [ 3 ] [+]  03 - PLT 1     (ACRE: under its named channels)
 *     VOLUME   [-]  60%  [+]         [L] [BOTH] [R]
 *     2ND CH   [-]  CH 4 [+]                              (TFAR)
 *     [ACTIVE] [KEY 1] [KEY 2] [KEY 3] [SPEAKER]
 *
 * With a radio plan or a PAC only an admin gets the frequency box
 * (EFUNC(common,canSetRadio); user, 2026-12-13). Every player saves and loads
 * his own setups (user, 2026-12-22).
 *
 * A line the radio cannot do is not drawn. Every press goes through
 * FUNC(radioPress). What the radios are comes from the voice mod's addon
 * (FUNC(radioRegister)), so this names no voice mod.
 *
 * While the board is open it is read again every RADIO_REFRESH_S and drawn
 * again only when something changed - a channel key, the radio's own screen, a
 * mute key - and never under a box being typed in.
 *
 * Arguments:
 * 0: Map display <DISPLAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_display] call tacbft_tacpad_fnc_radioBoard
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]]];

private _spec = GVAR(radioSpec);
if (isNull _display || {count _spec isEqualTo 0}) exitWith {};
([_display, _spec get "title", RADIO_APP_W, RADIO_APP_H, true] call FUNC(appFrame)) params ["", "_body"];
if (isNull _body) exitWith {};
uiNamespace setVariable [QGVAR(radioBody), _body];

// [[radio <HASHMAP>, ...], [[word, lit, what, value], ...]]. A radio: "id",
// "kind", "name", "power" (text), "freq" (text), "freqSet", "channel" (text),
// "channelBox" (the number to type over, "" for none), "channelSet",
// "volume" (0-1, -1 unknown), "ear" (RADIO_EARS), "second" (text, "" for no
// second channel), "chips" [[word, lit, what, value], ...].
private _read = [] call (_spec get "read");
_read params [["_radios", [], [[]]], ["_top", [], [[]]]];
GVAR(radioSeen) = str _read;

([] call FUNC(theme)) params ["_ground", "_ink", "_accent", "_line"];
private _muted = ["muted"] call FUNC(theme);
private _maySet = [] call EFUNC(common,canSetRadio);
(ctrlPosition _body) params ["", "", "_w"];
private _padX = PAD * HOST_W;
private _padY = PAD * HOST_H;
// Clear of the scrollbar.
private _rowW = _w - ([] call FUNC(scrollW)) - 2 * _padX;
private _rowH = ([TEXT_TITLE] call FUNC(textH)) + 2 * _padY;
private _freqH = ([TEXT_DISPLAY] call FUNC(textH)) + _padY;
private _y = _padY;

// One line of cells: [[name, column], ...] over the board's width.
private _fnc_line = {
    params ["_x0", "_y0", "_lineW", "_lineH", "_columns"];
    [[_x0, _y0, _lineW, _lineH], createHashMapFromArray [
        ["design", [RADIO_DESIGN_W, 1]],
        ["cols", _columns apply {_x select 1}],
        ["rows", [1]],
        ["gap", RADIO_GAP_U],
        ["cells", _columns apply {[_x select 0, _columns find _x, 0]}]
    ]] call FUNC(grid)
};
// A button: filled when it is what the radio is set to. The word is set
// smaller when a side pane leaves it too little room.
private _fnc_button = {
    params ["_rect", "_word", "_lit", "_what", "_id", "_value"];
    if (_lit) then {[_body, _rect, _ink] call FUNC(drawFill)};
    [_body, _rect, _ink, RULE_THIN] call FUNC(drawFrame);
    [_body, _rect, _word, [_ink, _ground] select _lit, TEXT_BODY, true, "center", false, "", true] call FUNC(drawText);
    private _hit = [_body, _rect, {
        params ["_ctrl"];
        (_ctrl getVariable [QGVAR(radioPress), []]) call FUNC(radioPress);
    }] call FUNC(drawHit);
    _hit setVariable [QGVAR(radioPress), [_what, _id, _value]];
    _hit
};
// Buttons side by side, all the same width: the line's width shared by them,
// or by _slots when that is more (a short last row of channels keeps the width).
private _fnc_buttons = {
    params ["_x0", "_y0", "_lineW", "_lineH", "_buttons", "_id", ["_slots", 0]];
    if (_buttons isEqualTo []) exitWith {};
    private _gap = RADIO_GAP_U * _rowW / RADIO_DESIGN_W;
    private _shares = (count _buttons) max _slots;
    private _each = (_lineW - _gap * (_shares - 1)) / _shares;
    {
        _x params ["_word", "_lit", "_what", "_value"];
        [[_x0 + _forEachIndex * (_each + _gap), _y0, _each, _lineH], _word, _lit, _what, _id, _value] call _fnc_button;
    } forEach _buttons;
};

if (_top isNotEqualTo []) then {
    [_padX, _y, _rowW, _rowH, _top, ""] call _fnc_buttons;
    _y = _y + _rowH + 2 * _padY;
};

// THE SETUP LIST (user, 2026-12-22: "the preset needs to be a drop down", "too
// easy to screw up your radio" with a button each; "change it so a player can
// make their own setups"): one drop-down holding the mission's DEFAULT and
// presaves (tac\bft\radio.hpp, EFUNC(common,radioPlan)), then the player's own
// setups (FUNC(radioSetups), LAST among them). Picking one changes nothing;
// LOAD puts it on his radios. DELETE for his own. Under it, a name and SAVE.
// Items: [key, name], the key "L:" a presave's id, "S:" an own setup's name.
private _layouts = [] call EFUNC(common,radioPlan);
private _own = keys ([] call FUNC(radioSetups));
_own sort true;
private _items = (_layouts apply {[RADIO_KEY_LAYOUT + (_x # 0), _x # 1]}) + (_own apply {[RADIO_KEY_SETUP + _x, _x]});
private _listAt = [];
if (_items isNotEqualTo []) then {
    if ((_items findIf {(_x # 0) == GVAR(radioPick)}) < 0) then {
        GVAR(radioPick) = RADIO_KEY_LAYOUT + (([] call EFUNC(common,radioLayout)) param [0, ""]);
        if ((_items findIf {(_x # 0) == GVAR(radioPick)}) < 0) then {GVAR(radioPick) = (_items # 0) # 0};
    };
    private _picked = _items select (_items findIf {(_x # 0) == GVAR(radioPick)});
    private _isOwn = (GVAR(radioPick) select [0, count RADIO_KEY_SETUP]) isEqualTo RADIO_KEY_SETUP;
    private _cells = [_padX, _y, _rowW, _rowH, [
        ["word", [GRID_UNITS, RADIO_WORD_U]], ["list", [GRID_FR, 1]], ["load", [GRID_UNITS, RADIO_LOAD_U]], ["drop", [GRID_UNITS, RADIO_DROP_U]]
    ]] call _fnc_line;
    [_body, _cells get "word", RADIO_SETUP_WORD, _accent, TEXT_TITLE, true, "left", true] call FUNC(drawText);
    _listAt = _cells get "list";
    [_body, _listAt, _ink, RULE_THIN] call FUNC(drawFrame);
    [_body, _listAt, format [RADIO_LIST_FORMAT, _picked # 1, RADIO_LIST_ARROW], _ink, TEXT_BODY, true, "left", false, "", true] call FUNC(drawText);
    ([_body, _listAt, {
        params ["_ctrl"];
        (_ctrl getVariable [QGVAR(radioPress), []]) call FUNC(radioPress);
    }] call FUNC(drawHit)) setVariable [QGVAR(radioPress), [RADIO_ACT_LIST, "", ""]];
    [_cells get "load", RADIO_LOAD_WORD, false, RADIO_ACT_APPLY, "", GVAR(radioPick)] call _fnc_button;
    if (_isOwn) then {
        [_cells get "drop", RADIO_DROP_WORD, false, RADIO_ACT_DROP, _picked # 1, ""] call _fnc_button;
    };
    _y = _y + _rowH + _padY;
};
if (_radios isNotEqualTo []) then {
    private _cells = [_padX, _y, _rowW, _rowH, [["word", [GRID_UNITS, RADIO_WORD_U]], ["box", [GRID_FR, 1]], ["save", [GRID_UNITS, RADIO_LOAD_U + RADIO_DROP_U + RADIO_GAP_U]]]] call _fnc_line;
    private _box = [_body, _cells get "box", "", RADIO_SETUP_TIP, RADIO_ACT_SAVE, ""] call FUNC(radioInput);
    [_body, _cells get "save", _accent] call FUNC(drawFill);
    [_body, _cells get "save", RADIO_SAVE_WORD, _ground, TEXT_TITLE, true, "center", true] call FUNC(drawText);
    private _hit = [_body, _cells get "save", {
        params ["_ctrl"];
        private _box = _ctrl getVariable [QGVAR(radioBox), controlNull];
        ((_box getVariable [QGVAR(radioPress), []]) + [ctrlText _box]) call FUNC(radioPress);
    }] call FUNC(drawHit);
    _hit setVariable [QGVAR(radioBox), _box];
    _y = _y + _rowH + 2 * _padY;
};

if (_radios isEqualTo []) then {
    [_body, [_padX, _y, _rowW, _rowH], _spec get "none", _muted, TEXT_TITLE, true, "left", true] call FUNC(drawText);
    _y = _y + _rowH + _padY;
};

{
    private _radio = _x;
    private _id = _radio get "id";
    private _top0 = _y;
    private _inX = 2 * _padX;
    private _inW = _rowW - 2 * _padX;
    _y = _y + _padY;

    private _cells = [_inX, _y, _inW, _rowH, [["kind", [GRID_UNITS, RADIO_KIND_U]], ["name", [GRID_FR, 1]], ["power", [GRID_UNITS, RADIO_SET_U]]]] call _fnc_line;
    [_body, _cells get "kind", _radio get "kind", _accent, TEXT_TITLE, true, "left", true] call FUNC(drawText);
    [_body, _cells get "name", _radio get "name", _ink, TEXT_TITLE, true, "left", false, "", true] call FUNC(drawText);
    [_body, _cells get "power", _radio get "power", _muted, TEXT_TITLE, false, "right"] call FUNC(drawText);
    _y = _y + _rowH;

    // THE CHANNELS ACROSS THE TOP (user, 2026-12-22): a button each, the one he
    // is on lit, RADIO_CHANNELS_ROW a row. Where the voice mod's addon gives
    // them all (channelsOnly), they take the CHANNEL line's place.
    private _channels = _radio getOrDefault ["channels", []];
    private _rows = ceil (count _channels / RADIO_CHANNELS_ROW);
    for "_r" from 0 to _rows - 1 do {
        [_inX, _y, _inW, _rowH, _channels select [_r * RADIO_CHANNELS_ROW, RADIO_CHANNELS_ROW], _id, RADIO_CHANNELS_ROW min count _channels] call _fnc_buttons;
        _y = _y + _rowH + _padY;
    };

    private _freqSet = _radio get "freqSet";
    _cells = [_inX, _y, _inW, _freqH, [["freq", [GRID_FR, 1]], ["box", [GRID_UNITS, RADIO_BOX_U]], ["set", [GRID_UNITS, RADIO_SET_U]]]] call _fnc_line;
    [_body, _cells get "freq", _radio get "freq", _ink, TEXT_DISPLAY, true, "left", false, FONT_MONO, true] call FUNC(drawText);
    if (_freqSet && !_maySet) then {
        (_cells get "box") params ["_bx"];
        [_body, [_bx, _y, _inX + _inW - _bx, _freqH], RADIO_LOCKED_WORD, _muted, TEXT_BODY, false, "right", false, "", true] call FUNC(drawText);
    };
    if (_freqSet && _maySet) then {
        (_cells get "box") params ["_bx", "", "_bw"];
        (_cells get "set") params ["_sx", "", "_sw"];
        private _by = _y + (_freqH - _rowH) / 2;
        private _box = [_body, [_bx, _by, _bw, _rowH], "", RADIO_FREQ_TIP, RADIO_ACT_FREQ, _id] call FUNC(radioInput);
        [_body, [_sx, _by, _sw, _rowH], _accent] call FUNC(drawFill);
        [_body, [_sx, _by, _sw, _rowH], RADIO_SET_WORD, _ground, TEXT_TITLE, true, "center", true] call FUNC(drawText);
        private _hit = [_body, [_sx, _by, _sw, _rowH], {
            params ["_ctrl"];
            private _box = _ctrl getVariable [QGVAR(radioBox), controlNull];
            ((_box getVariable [QGVAR(radioPress), []]) + [ctrlText _box]) call FUNC(radioPress);
        }] call FUNC(drawHit);
        _hit setVariable [QGVAR(radioBox), _box];
    };
    _y = _y + _freqH + _padY;

    private _stepColumns = [["word", [GRID_UNITS, RADIO_WORD_U]], ["less", [GRID_UNITS, RADIO_STEP_U]], ["value", [GRID_UNITS, RADIO_VALUE_U]], ["more", [GRID_UNITS, RADIO_STEP_U]], ["rest", [GRID_FR, 1]]];

    if (_channels isEqualTo [] || {!(_radio getOrDefault ["channelsOnly", false])}) then {
        _cells = [_inX, _y, _inW, _rowH, _stepColumns] call _fnc_line;
        [_body, _cells get "word", RADIO_CHANNEL_WORD, _muted, TEXT_BODY, false, "left", false, "", true] call FUNC(drawText);
        if (_radio get "channelSet") then {
            private _number = _radio get "channelBox";
            [_cells get "less", "-", false, RADIO_ACT_CHANNEL_STEP, _id, -1] call _fnc_button;
            [_cells get "more", "+", false, RADIO_ACT_CHANNEL_STEP, _id, 1] call _fnc_button;
            if (_number isEqualTo "") then {
                (_cells get "rest") params ["_tx", "", "_tw"];
                [_body, [_tx, _y, _tw, _rowH], _radio get "channel", _ink, TEXT_TITLE, true, "left", false, "", true] call FUNC(drawText);
            } else {
                [_body, _cells get "value", _number, RADIO_CHANNEL_TIP, RADIO_ACT_CHANNEL, _id] call FUNC(radioInput);
                [_body, _cells get "rest", _radio get "channel", _ink, TEXT_TITLE, true, "left", false, "", true] call FUNC(drawText);
            };
        } else {
            (_cells get "less") params ["_tx"];
            [_body, [_tx, _y, _inX + _inW - _tx, _rowH], _radio get "channel", _ink, TEXT_TITLE, true, "left", false, "", true] call FUNC(drawText);
        };
        _y = _y + _rowH + _padY;
    };

    private _volume = _radio get "volume";
    if (_volume >= 0) then {
        _cells = [_inX, _y, _inW, _rowH, _stepColumns] call _fnc_line;
        [_body, _cells get "word", RADIO_VOLUME_WORD, _muted, TEXT_BODY, false, "left", false, "", true] call FUNC(drawText);
        [_cells get "less", "-", false, RADIO_ACT_VOLUME_STEP, _id, -1] call _fnc_button;
        [_body, _cells get "value", format ["%1%2", round (_volume * 100), "%"], _ink, TEXT_TITLE, true, "center", false, FONT_MONO, true] call FUNC(drawText);
        [_cells get "more", "+", false, RADIO_ACT_VOLUME_STEP, _id, 1] call _fnc_button;
        (_cells get "rest") params ["_ex", "", "_ew"];
        private _ear = _radio get "ear";
        [_ex, _y, _ew, _rowH, RADIO_EARS apply {
            _x params ["_word", "_side"];
            [_word, _side isEqualTo _ear, RADIO_ACT_EAR, _side]
        }, _id] call _fnc_buttons;
        _y = _y + _rowH + _padY;
    };

    private _second = _radio get "second";
    if (_second isNotEqualTo "") then {
        _cells = [_inX, _y, _inW, _rowH, _stepColumns] call _fnc_line;
        [_body, _cells get "word", RADIO_SECOND_WORD, _muted, TEXT_BODY, false, "left", false, "", true] call FUNC(drawText);
        [_cells get "less", "-", false, RADIO_ACT_SECOND_STEP, _id, -1] call _fnc_button;
        [_body, _cells get "value", _second, _ink, TEXT_TITLE, true, "center", false, "", true] call FUNC(drawText);
        [_cells get "more", "+", false, RADIO_ACT_SECOND_STEP, _id, 1] call _fnc_button;
        _y = _y + _rowH + _padY;
    };

    private _chips = _radio get "chips";
    if (_chips isNotEqualTo []) then {
        [_inX, _y, _inW, _rowH, _chips, _id] call _fnc_buttons;
        _y = _y + _rowH + _padY;
    };

    [_body, [_padX, _top0, _rowW, _y - _top0], _line, RULE_THIN] call FUNC(drawFrame);
    _y = _y + 2 * _padY;
} forEach _radios;

// THE OPEN SETUP LIST, drawn last so it lies over the radios under it: a row
// per item, the picked one lit. A press picks it and closes the list.
if (GVAR(radioListOpen) && {_listAt isNotEqualTo []}) then {
    _listAt params ["_lx", "_ly", "_lw", "_lh"];
    {
        _x params ["_key", "_name"];
        private _rect = [_lx, _ly + (_forEachIndex + 1) * _lh, _lw, _lh];
        private _lit = _key == GVAR(radioPick);
        [_body, _rect, [_ground, _ink] select _lit] call FUNC(drawFill);
        [_body, _rect, _ink, RULE_THIN] call FUNC(drawFrame);
        [_body, _rect, _name, [_ink, _ground] select _lit, TEXT_BODY, true, "left", false, "", true] call FUNC(drawText);
        ([_body, _rect, {
            params ["_ctrl"];
            (_ctrl getVariable [QGVAR(radioPress), []]) call FUNC(radioPress);
        }] call FUNC(drawHit)) setVariable [QGVAR(radioPress), [RADIO_ACT_PICK, "", _key]];
    } forEach _items;
};

// Back to where it was scrolled - now, and again once the engine has measured
// the new content.
if (GVAR(radioScroll) > 0) then {
    _body ctrlSetScrollValues [GVAR(radioScroll), -1];
    [{
        params ["_body", "_at"];
        if (!isNull _body) then {_body ctrlSetScrollValues [_at, -1]};
    }, [_body, GVAR(radioScroll)]] call CBA_fnc_execNextFrame;
};

[] call FUNC(radioRefresh);
