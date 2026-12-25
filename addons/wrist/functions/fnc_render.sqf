#include "script_component.hpp"
/*
 * Author: YonV
 * Draws the current screen into the watch's controls (docs/DESIGN_WATCH.md
 * section 3b, as DESIGN_WATCH_MOCKUPS.html draws it), every WRIST_TICK while
 * the watch is up and on every key:
 *
 * - the screen ground in the theme's ground colour (behind the watch art)
 * - the ring (FUNC(renderRing))
 * - the status line: link dot and word, active net short name, a mark while
 *   someone talks
 * - the screen's zones where its layout puts them: label, main, second line,
 *   accent line (in the accent, or on its box)
 * - the six page dots, the current one in the accent
 * - the screen's drawn parts (FUNC(renderGraphics))
 * - the backlight: auto lit at night with F4 to turn it off, manual off until
 *   F4. Unlit at night the screen's marks are dim
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_wrist_fnc_render
 *
 * Public: No
 */

private _ctrls = GVAR(ctrls);
if (count _ctrls isEqualTo 0) exitWith {};

private _screen = GVAR(screen);
private _data = [_screen] call FUNC(screenData);
([] call FUNC(statusData)) params ["_showLink", "_word", "_linkRgba", "_jammed", "_net", "_talking"];
([] call FUNC(ringData)) params ["_heading", "_waypoints"];

private _ground = ["ground"] call FUNC(colour);
private _ink = ["ink"] call FUNC(colour);
private _accent = ["accent"] call FUNC(colour);

(_ctrls get "ground") ctrlSetBackgroundColor _ground;

[_heading, _waypoints, _jammed] call FUNC(renderRing);

// The status line.
private _status = _screen in WRIST_STATUS_SCREENS;
[_ctrls get "linkDot", STATUS_DOT_X, STATUS_DOT_Y, STATUS_DOT_R, _linkRgba, _status && _showLink] call FUNC(disc);
[_ctrls get "linkWord", ["", _word] select (_status && _showLink), [STATUS_WORD_X, STATUS_Y, STATUS_SIZE, FONT_LABEL, STATUS_ALPHA, ANCHOR_LEFT], _ink] call FUNC(text);
private _netCtrl = _ctrls get "net";
[_netCtrl, ["", _net] select _status, [STATUS_NET_X, STATUS_Y, STATUS_SIZE, FONT_LABEL_BOLD, STATUS_ALPHA, ANCHOR_CENTRE], _ink] call FUNC(text);
private _talkX = 0;
if (_status && _talking && _net isNotEqualTo "") then {
    GVAR(geom) params ["", "", "_uw"];
    _talkX = STATUS_NET_X + (ctrlTextWidth _netCtrl) / _uw / 2 + TALK_GAP + NET_DOT_R;
};
[_ctrls get "talk", _talkX, STATUS_Y - NET_DOT_RISE, NET_DOT_R, ["link"] call FUNC(colour), _talkX isNotEqualTo 0] call FUNC(disc);

// The zones.
private _layout = (WRIST_LAYOUT) getOrDefault [_screen, createHashMap];
private _box = _layout getOrDefault [ZONE_BOX, []];
private _accentText = _data getOrDefault [ZONE_ACCENT, ""];
private _boxCtrl = _ctrls get ZONE_BOX;
private _accentRgba = _accent;
_boxCtrl ctrlShow (_box isNotEqualTo [] && _accentText isNotEqualTo "");
if (_box isNotEqualTo []) then {
    _box params ["_bx", "_by", "_bw", "_bh", "_kind"];
    if (_kind isEqualTo BOX_ACCENT) then {
        _boxCtrl ctrlSetBackgroundColor _accent;
        _accentRgba = [_ground select 0, _ground select 1, _ground select 2, 1];
    } else {
        _boxCtrl ctrlSetBackgroundColor [_ground select 0, _ground select 1, _ground select 2, BOX_GROUND_ALPHA];
        _accentRgba = _ink;
    };
    [_boxCtrl, [_bx, _by, _bw, _bh]] call FUNC(place);
};
{
    private _rgba = [_ink, _accentRgba] select (_x isEqualTo ZONE_ACCENT);
    [_ctrls get _x, _data getOrDefault [_x, ""], _layout getOrDefault [_x, []], _rgba] call FUNC(text);
} forEach ZONES_TEXT;

// The page dots.
private _page = WRIST_SCREENS find _screen;
private _off = [_ink select 0, _ink select 1, _ink select 2, PAGE_OFF_ALPHA];
for "_i" from 0 to (count WRIST_SCREENS - 1) do {
    [_ctrls get format ["page%1", _i], PAGE_X0 + _i * PAGE_STEP, PAGE_Y, PAGE_R, [_off, _accent] select (_i isEqualTo _page)] call FUNC(disc);
};

[_screen, _data] call FUNC(renderGraphics);

// The backlight.
private _night = sunOrMoon < NIGHT_SUN;
private _lit = [GVAR(lightFlip), _night isNotEqualTo GVAR(lightFlip)] select (GVAR(backlight) isEqualTo BACKLIGHT_AUTO);
private _fade = [0, 1 - UNLIT_NIGHT_ALPHA] select (_night && !_lit);
if (_fade isNotEqualTo GVAR(fade)) then {
    GVAR(fade) = _fade;
    {
        _x ctrlSetFade _fade;
        _x ctrlCommit 0;
    } forEach GVAR(content);
};
