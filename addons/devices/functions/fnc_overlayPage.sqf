#include "script_component.hpp"
/*
 * Author: YonV
 * One walking device's app page (user, 2026-12-06: "a way to display apps
 * while walking"): over the device's map, the app a key shows
 * (FUNC(overlayPageSet)) - the app's live tile drawn large, the screen's
 * ground under it:
 *
 *     kicker      the app's name
 *     qualifier   its tile's qualifier, dim
 *     value       bold, in the tile state's colour (PAGE_STATES)
 *     detail      its tile's detail line
 *
 * A page with an arrow (GVAR(pageArrows): the NAV page, step 18) has it turned
 * at its top, the text under it.
 *
 * An app with its own small view draws that instead (GVAR(pageViews), app id
 * -> code called with [tile, lines of room, slot, text colour, dim colour]
 * that answers the lines, or [] for the tile): MSG's thread list
 * (FUNC(overlayMsg)), C2's measures (tacbft_c2_fnc_pageView). A view may
 * answer a table instead - a HashMap laid out in columns by
 * FUNC(overlayTable): SQUAD (tacbft_app_squad_fnc_pageView), RADIO
 * (FUNC(radioPageView)).
 *
 * THE PHONE'S PAGE ONLY. A side panel (3:5) has layout A (FUNC(sidePage)).
 *
 * The map's own page, an app no longer offered, or not allowed (the RADIO app
 * has the screen) draws nothing and clears what it drew. Set only when what it
 * shows changed (EFUNC(tacpad,changed)).
 *
 * Arguments:
 * 0: The layer's display <DISPLAY>
 * 1: Its rows (FUNC(overlayRows)) <HASHMAP>
 * 2: Allowed to take the screen <BOOL>
 * 3: Slot, 0 or 1 (OVERLAY_SLOTS) <NUMBER>
 *
 * Return Value:
 * Drawn <BOOL>
 *
 * Example:
 * [_display, _rows, true, 0] call tacbft_devices_fnc_overlayPage
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]], ["_rows", createHashMap, [createHashMap]], ["_allowed", false, [false]], ["_slot", 0, [0]]];

if (isNull _display) exitWith {false};
private _ctrls = _display getVariable [QGVAR(pageCtrls), []];

// A SIDE PANEL (3:5) HAS ITS OWN LAYOUT (owner, 2026-12-23: "you can not take
// the phone layout and make it fit"): layout A, FUNC(sidePage).
if (_rows getOrDefault ["portrait", false]) exitWith {
    {ctrlDelete _x} forEach _ctrls;
    _display setVariable [QGVAR(pageCtrls), []];
    _display setVariable [QGVAR(pageShown), []];
    [_display, _rows, _allowed, _slot] call FUNC(sidePage)
};
// The phone: what a side panel drew on this display goes (the slot may have
// worn a side panel before).
if ((_display getVariable [QGVAR(sideCtrls), []]) isNotEqualTo []) then {
    [_display, [0, 0, 0, 0], _rows, createHashMap, ""] call FUNC(sideDraw);
};
private _page = GVAR(pages) param [_slot, PAGE_MAP];
private _at = GVAR(pageTiles) findIf {(_x # 0) isEqualTo _page};
if (!_allowed || _page isEqualTo PAGE_MAP || _at < 0) exitWith {
    {ctrlDelete _x} forEach _ctrls;
    _display setVariable [QGVAR(pageCtrls), []];
    _display setVariable [QGVAR(pageShown), []];
    false
};

private _tile = GVAR(pageTiles) select _at;
private _area = _rows getOrDefault ["map", [0, 0, 0, 0]];
private _textH = _rows getOrDefault ["textH", 0];
([] call EFUNC(tacpad,theme)) params ["_ground", "_ink"];
// The nav arrow is in the nav lines' colour (FUNC(mfAccent)).
private _accent = [] call FUNC(mfAccent);

// THE ARROW (docs/new/PLAN_ATAK_STYLE.md step 18): a page with one
// (GVAR(pageArrows): the NAV page) has it at its top, centred, turned; the
// text goes under it. Square on the screen.
private _turn = [] call (GVAR(pageArrows) getOrDefault [_page, {PAGE_ARROW_NONE}]);
if (isNil "_turn" || {!(_turn isEqualType 0)}) then {_turn = PAGE_ARROW_NONE};
private _arrowRect = [0, 0, 0, 0];
private _textArea = _area;
if (_turn >= 0) then {
    _area params ["_ax", "_ay", "_aw", "_ah"];
    private _arrowH = (_ah * PAGE_ARROW_K) min (_aw * PAGE_ARROW_W_K * pixelH / pixelW);
    private _arrowW = _arrowH * pixelW / pixelH;
    _arrowRect = [_ax + (_aw - _arrowW) / 2, _ay, _arrowW, _arrowH];
    _textArea = [_ax, _ay + _arrowH, _aw, _ah - _arrowH];
};

_tile params ["", ["_kicker", "", [""]], ["_qualifier", "", [""]], ["_value", "", [""]], ["_detail", "", [""]], ["_state", "rest", [""]], ["_icon", "", [""]]];
private _dim = [_ink # 0, _ink # 1, _ink # 2, OVERLAY_DIM_ALPHA];
private _stateColour = [_ink, COLOUR_NET_OK, COLOUR_WARN, COLOUR_ALERT, _dim] param [(PAGE_STATES find _state) max 0, _ink];
private _fnc_hex = {[_this] call EFUNC(tacpad,hexOf)};
private _fnc_safe = {[_this] call EFUNC(tacpad,xmlSafe)};

// AN APP'S OWN SMALL VIEW (DESIGN_OS.md 7.3), where it registered one
// (GVAR(pageViews): MSG's thread list, C2's measures): its lines, left
// aligned. A view that answers [] leaves the tile.
private _lines = [_tile, floor ((_textArea # 3) / (_textH max MSG_PAGE_MIN_H)) - 1, _slot, _ink, _dim] call (GVAR(pageViews) getOrDefault [_page, {[]}]);
if (isNil "_lines") then {_lines = []};
// A view that answers a table (a HashMap: head, columns, rows, foot) is laid
// out in columns (FUNC(overlayTable)).
if (_lines isEqualType createHashMap) exitWith {
    [_display, _area, _textH, _lines] call FUNC(overlayTable)
};
private _msg = _lines isNotEqualTo [];
if (!_msg) then {_lines = [
    format ["<t font='RobotoCondensedBold' color='%1'>%2%3</t>", _ink call _fnc_hex,
        ["", format ["<img image='%1'/> ", _icon]] select (_icon isNotEqualTo ""), _kicker call _fnc_safe],
    format ["<t color='%1'>%2</t>", _dim call _fnc_hex, _qualifier call _fnc_safe],
    "",
    format ["<t font='%1' color='%2'>%3</t>", FONT_MONO_BOLD, _stateColour call _fnc_hex, _value call _fnc_safe],
    format ["<t color='%1'>%2</t>", _ink call _fnc_hex, _detail call _fnc_safe]
]};

private _shown = [_lines, _area, _textH, _ground, _ink, round _turn, _accent];
private _whole = (count _ctrls) isEqualTo 3 && {(_ctrls findIf {isNull _x}) < 0} && {!(_display getVariable [QGVAR(pageTable), false])};
_display setVariable [QGVAR(pageTable), false];
if (_whole && {(_display getVariable [QGVAR(pageShown), []]) isEqualTo _shown}) exitWith {true};
_display setVariable [QGVAR(pageShown), _shown];

if (!_whole) then {
    {ctrlDelete _x} forEach _ctrls;
    _ctrls = [_display ctrlCreate ["RscText", -1], _display ctrlCreate ["RscStructuredText", -1], _display ctrlCreate ["RscPicture", -1]];
    _display setVariable [QGVAR(pageCtrls), _ctrls];
};
_ctrls params ["_back", "_text", "_arrow"];

private _fade = 1 - (GVAR(overlayOpacity) max 0 min 1);
_back ctrlSetPosition _area;
_back ctrlSetBackgroundColor [_ground # 0, _ground # 1, _ground # 2, 1];
_back ctrlSetFade _fade;
_text ctrlSetPosition _textArea;
_text ctrlSetFontHeight _textH;
_arrow ctrlShow (_turn >= 0);
_arrow ctrlSetText PAGE_ARROW_TEX;
_arrow ctrlSetTextColor _accent;
_arrow ctrlSetPosition _arrowRect;
_arrow ctrlSetAngle [_turn max 0, PAGE_ARROW_CENTRE, PAGE_ARROW_CENTRE];
_arrow ctrlSetFade _fade;
_text ctrlSetBackgroundColor [0, 0, 0, 0];
_text ctrlSetStructuredText parseText format ["<t align='%1'>%2</t>", ["center", "left"] select _msg, _lines joinString "<br/>"];
_text ctrlSetFade _fade;
{_x ctrlCommit 0} forEach _ctrls;

true
