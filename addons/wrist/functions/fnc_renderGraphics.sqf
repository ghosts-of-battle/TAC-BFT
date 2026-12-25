#include "script_component.hpp"
/*
 * Author: YonV
 * The drawn parts of a screen besides its text (docs/DESIGN_WATCH.md section
 * 5, as DESIGN_WATCH_MOCKUPS.html section 2 draws them), each shown only on
 * its own screen:
 *
 * - Squad: two range rings, your arrow at the centre, heading up, each member
 *   a dot in his team colour with his role; stale ones faded
 * - Nav: an arrow that points at the waypoint
 * - HALO: the arc that empties as you fall to the opening height
 * - Net: the other nets, each with an activity dot; muted ones dimmed
 *
 * Arguments:
 * 0: Screen id <STRING>
 * 1: Zones, from FUNC(screenData) <HASHMAP>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_screen, _data] call tacbft_wrist_fnc_renderGraphics
 *
 * Public: No
 */

params [["_screen", SCREEN_TIME, [""]], ["_data", createHashMap, [createHashMap]]];

private _ctrls = GVAR(ctrls);
private _ink = ["ink"] call FUNC(colour);
private _line = ["line"] call FUNC(colour);
private _accent = ["accent"] call FUNC(colour);

// --- Squad
private _squad = _screen isEqualTo SCREEN_SQUAD;
private _range = _ctrls get "range";
_range ctrlShow _squad;
_range ctrlSetTextColor _line;
private _self = _ctrls get "self";
_self ctrlShow _squad;
_self ctrlSetTextColor _ink;
private _dots = _data getOrDefault ["dots", []];
for "_i" from 0 to (WRIST_DOTS - 1) do {
    private _entry = _dots param [_i, []];
    private _shown = _squad && {_entry isNotEqualTo []};
    private _letter = _ctrls get format ["memberText%1", _i];
    if (!_shown) then {
        (_ctrls get format ["member%1", _i]) ctrlShow false;
        _letter ctrlShow false;
        continue;
    };
    _entry params ["_dx", "_dy", "_rgb", "_alpha", "_role"];
    private _mx = _dx * RADAR_R;
    private _my = _dy * RADAR_R;
    [_ctrls get format ["member%1", _i], _mx, _my, MEMBER_R, _rgb + [_alpha]] call FUNC(disc);
    [_letter, _role, [_mx, _my + MEMBER_TEXT_DROP, MEMBER_TEXT_SIZE, FONT_LABEL_BOLD, _alpha, ANCHOR_CENTRE], LETTER_RGBA] call FUNC(text);
};

// --- Nav
private _arrow = _ctrls get "arrow";
private _toward = _data getOrDefault ["arrow", []];
_arrow ctrlShow (_toward isNotEqualTo []);
if (_toward isNotEqualTo []) then {
    _toward params ["_bearing"];
    _arrow ctrlSetTextColor (["waypoint"] call FUNC(colour));
    [_arrow, [ARROW_ORBIT * sin _bearing - ARROW_BOX / 2, -ARROW_ORBIT * cos _bearing - ARROW_BOX / 2, ARROW_BOX, ARROW_BOX]] call FUNC(place);
    _arrow ctrlSetAngle [_bearing, ROTATE_CENTRE, ROTATE_CENTRE];
    _arrow ctrlCommit 0;
};

// --- HALO
private _halo = _screen isEqualTo SCREEN_HALO;
private _track = _ctrls get "track";
_track ctrlShow _halo;
_track ctrlSetTextColor _line;
private _fill = _data getOrDefault ["arc", []];
private _lit = [0, round ((_fill param [0, 0]) * ARC_DOTS)] select (_halo && {_fill isNotEqualTo []});
for "_i" from 0 to (ARC_DOTS - 1) do {
    private _dot = _ctrls get format ["arc%1", _i];
    _dot ctrlShow (_i < _lit);
    _dot ctrlSetTextColor _accent;
};

// --- Net
private _nets = [[], _data getOrDefault ["nets", []]] select (_screen isEqualTo SCREEN_NET);
private _green = ["link"] call FUNC(colour);
for "_i" from 0 to (NET_ROWS - 1) do {
    private _row = _nets param [_i, []];
    private _shown = _row isNotEqualTo [];
    _row params [["_text", ""], ["_talking", false], ["_muted", false]];
    private _y = NET_ROW_Y + _i * NET_ROW_STEP;
    private _dotRgba = [[_ink select 0, _ink select 1, _ink select 2, NET_DOT_OFF_ALPHA], _green] select _talking;
    [_ctrls get format ["netDot%1", _i], NET_DOT_X, _y - NET_DOT_RISE, NET_DOT_R, _dotRgba, _shown] call FUNC(disc);
    [_ctrls get format ["netText%1", _i], _text, [NET_TEXT_X, _y, NET_TEXT_SIZE, FONT_LABEL, [NET_TEXT_ALPHA, NET_MUTED_ALPHA] select _muted, ANCHOR_LEFT], _ink] call FUNC(text);
    [_ctrls get format ["netTag%1", _i], ["", NET_TAG] select (_shown && _muted), [NET_TAG_X, _y, NET_TAG_SIZE, FONT_LABEL, NET_TAG_ALPHA, ANCHOR_RIGHT], _ink] call FUNC(text);
};
