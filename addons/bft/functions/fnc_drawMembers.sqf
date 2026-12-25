#include "script_component.hpp"
/*
 * Author: YonV
 * Draws the tracked members on the map: each man is his label - his member
 * number, then his name unless the player picked NUMBER ONLY
 * (tacbft_bft_memberLabel) - in his fire team's colour, outlined, centred
 * where he is, with a ring round it while he is talking
 * (docs/DESIGN_BFT_MEMBERS.md). Only you keep a circle, with a soft cone
 * where you face. Every man his own mark at every zoom;
 * every label is the one size on a faint strip (FUNC(drawLabel)). Runs on
 * the map control's Draw event every frame - the map, the tablet and the
 * phone all hang it - off the member list and voice table
 * FUNC(draw) rebuilds on its own tick; this file decides nothing about WHO,
 * only how they look.
 *
 * NO SECOND ICON (user, 2026-12-20): the number used to be a circle of its
 * own beside the name; now the number is the start of the label.
 *
 * THE WALKING VIEW'S MARKS (docs/DESIGN_PHONE_WALKING.md, "Map") are drawn
 * only on a map control that asks for them, as drawSelf is asked for, so the
 * map screen and the tablet draw as they always did:
 * - tacbft_bft_selfLarge <BOOL>: your own icon larger, a plain disc with the
 *   dark arrow of your facing. It is still the one icon of this draw - never
 *   a second one over it (user, 2026-10-22).
 * - tacbft_bft_memberMarks <HASHMAP>: hashValue of a man -> [wounded, no
 *   link]. Wounded: a red + off his label's lower right. No link: his label
 *   greyed. The table is the asker's
 *   (tacbft_devices_fnc_overlayMarks); this file decides neither.
 *
 * Arguments (Draw event):
 * 0: The map control <CONTROL>
 *
 * Return Value:
 * None
 *
 * Example:
 * _map ctrlAddEventHandler ["Draw", {_this call tacbft_bft_fnc_drawMembers}]
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]]];

// The track table first: every other track sits under the squad circles.
[_map] call FUNC(drawTracks);

if (!GVAR(on) || GVAR(memberMarkers) isEqualTo 0) exitWith {};
private _members = GVAR(memberUnits);
if (isNil "_members") exitWith {};
// A MAP THE ENGINE DRAWS NO "YOU" ON (the tablet's, user 2026-11-05: "i
// should see myself and my team"): FUNC(draw) leaves you out where the engine
// already shows you, so a map flagged drawSelf puts you back.
if (_map getVariable [QGVAR(drawSelf), false] && {alive ACE_player} && {!(ACE_player in _members)}) then {
    _members = +_members; // a copy: the shared list stays as FUNC(draw) left it
    _members pushBack ACE_player;
};
if (_members isEqualTo []) exitWith {};
// Your squadmates are drawn from their track records: a red link freezes them
// where they last reported, with the no-GPS slash, and they fade at the stale
// timer - the map never blanks (DESIGN_BFT_UI.md section 7).
private _tracks = GVAR(tracks);
private _now = CBA_missionTime;
private _fade = GVAR(staleFade) / PERCENT;
private _half = TRACK_SIZE * TRACK_SLASH_PX;

// The ACE3 / vanilla team colours.
private _teams = createHashMapFromArray TEAM_RGBA;
private _voice = missionNamespace getVariable [QGVAR(memberVoice), createHashMap];
private _buddy = [ACE_player] call FUNC(buddyOf);
// SETTINGS > BFT's friendly filter at "none" leaves only you (DESIGN_BFT_UI.md section 11).
private _noFriendly = ([FILTER_FRIENDLY] call FUNC(filter)) isEqualTo FRIENDLY_NONE;
// The squad layer: rolled up or off leaves only you - FUNC(drawPrepare) draws
// the roll-up.
private _squadShow = (missionNamespace getVariable [QGVAR(drawShow), createHashMap]) getOrDefault [LAYER_SQUAD, SHOW_YES];
// The walking view's marks, when this map control asks for them (header).
private _selfLarge = _map getVariable [QGVAR(selfLarge), false];
private _marks = _map getVariable [QGVAR(memberMarks), createHashMap];
// NO ROLL-UP (user, 2026-12-24: "I do not need a group marker on top of my
// own squad ... I need individual squad markers"): every man his own mark at
// every zoom.
// THE NUMBER KEY's lines (FUNC(drawMemberKey)), while the map shows numbers
// without names, on every map.
private _keyLines = [];
private _keyed = GVAR(memberLabel) isNotEqualTo MEMBER_LABEL_FULL || GVAR(trackLabels) isEqualTo LABEL_OFF;
// The one text size, for the wounded +.
private _textSize = if (isNil QEFUNC(tacpad,fontH)) then {LABEL_SIZE_ALONE} else {[] call EFUNC(tacpad,fontH)};
// Metres a pixel on this map, for your facing cone.
private _mpp = (_map ctrlMapScreenToWorld [0.5, 0.5]) distance2D (_map ctrlMapScreenToWorld [0.5 + pixelW, 0.5]);

{
    if (isNull _x || {!alive _x}) then {continue};

    private _self = _x isEqualTo ACE_player;
    // NONE OF YOUR OWN IN A VEHICLE (user, 2026-12-24: "I don't need a personal
    // marker when I'm in an aircraft or vehicle"): the vehicle's mark is you.
    if (_self && {!isNull objectParent _x}) then {continue};
    if (!_self && _noFriendly) then {continue};
    if (!_self && {_squadShow in [SHOW_NO, SHOW_ROLLED]}) then {continue};
    private _large = _self && _selfLarge;
    private _msize = MEMBER_SIZE * ([1, MEMBER_SELF_SCALE] select _large);
    (_marks getOrDefault [hashValue _x, [false, false]]) params ["_wounded", "_noLink"];
    private _pos = getPosATLVisual _x;
    private _dir = getDirVisual _x;
    private _flag = "";
    private _stale = false;
    private _gpsOk = true;
    // EVERYONE BUT YOU NEEDS A REPORT (FUNC(trackTick)): every tickSquad
    // seconds, from his device. No record: he has never reported - no device
    // - and is not drawn.
    if (!_self) then {
        private _rec = _tracks getOrDefault [hashValue _x, []];
        if (_rec isEqualTo []) then {continue};
        private _state = [_rec, _now] call FUNC(trackState);
        if (_state isEqualTo STATE_DROPPED) then {continue};
        _stale = _state isEqualTo STATE_STALE;
        _gpsOk = _rec select TRACK_GPS;
        // LIVE, HE IS WHERE HE IS (user, 2026-12-24: "The numbers that are on
        // the squad members are not real time"): every frame while his link
        // is live and he has GPS; stale or no GPS, where he last reported.
        if (_stale || !_gpsOk) then {
            _pos = _rec select TRACK_POS;
            _dir = _rec select TRACK_DIR;
        };
        if (_stale || GVAR(trackLabels) isEqualTo LABEL_CALLSIGN_AGE) then {
            _flag = " " + ([_now - (_rec select TRACK_LAST)] call FUNC(ageText));
        };
    };
    private _fill = _teams getOrDefault [assignedTeam _x, _teams get "MAIN"];

    // Down, not out: an unconscious man is drawn at half strength.
    // Stale: same circle and team colour at the stale fade - it does not turn grey.
    private _alpha = ([1, MEMBER_DOWN_ALPHA] select (lifeState _x isEqualTo "INCAPACITATED")) * ([1, _fade] select _stale);
    _fill = (_fill select [0, 3]) + [_alpha];

    // THE KEY HAS HIM ZOOMED OUT TOO (user, 2026-12-24: "as
    // I zoom out, they just disappear"; the walking views open zoomed out).
    if (_keyed && !_self) then {_keyLines pushBack [[_x] call FUNC(memberNumber), name _x, _fill]};

    // 1. the voice ring - green on a radio net, pale green in direct voice
    // (user, 2026-12-24: red is only for bad)
    private _talking = (_voice getOrDefault [hashValue _x, [objNull, VOICE_NONE]]) select 1;
    if (GVAR(memberVoiceRings) && _talking > VOICE_NONE) then {
        _map drawIcon [MEMBER_RING, [RING_DIRECT, RING_RADIO] select (_talking isEqualTo VOICE_RADIO), _pos, _msize, _msize, 0, "", 0];
    };

    // THE LABEL IS THE MARK (user, 2026-12-20: "can we not add the extra icon,
    // and make the number part of the name, then add an option for name and
    // number or just number"): his member number, then his name unless the
    // player picked NUMBER ONLY (tacbft_bft_memberLabel), in his team colour,
    // outlined, centred where he is. Names off leave the number.
    private _number = str ([_x] call FUNC(memberNumber));
    private _named = GVAR(memberLabel) isEqualTo MEMBER_LABEL_FULL && GVAR(trackLabels) isNotEqualTo LABEL_OFF;
    private _label = ([_number, format ["%1 %2", _number, name _x]] select _named) + _flag;
    // No link to him: his label greyed.
    private _textColour = [_fill, [MEMBER_NOLINK_RGBA select 0, MEMBER_NOLINK_RGBA select 1, MEMBER_NOLINK_RGBA select 2, _alpha]] select _noLink;

    if (_self) then {
        // YOU keep your circle - the one icon that is yours (user,
        // 2026-10-22) - with a soft cone where you face, as a phone map shows
        // it (user, 2026-12-24), and your label beside it.
        {
            _x params ["_reach", "_alphaK"];
            private _len = SELF_CONE_PX * _reach * _mpp;
            private _cone = (_fill select [0, 3]) + [SELF_CONE_ALPHA * _alphaK * _alpha];
            _map drawTriangle [[_pos, _pos getPos [_len, _dir - SELF_CONE_HALF], _pos getPos [_len, _dir + SELF_CONE_HALF]], _cone, LABEL_FILL];
        } forEach [[1, 1], [SELF_CONE_INNER, 1]];
        // No dot of your own over you, white or black (user, 2026-12-24: "I
        // do not need a dot to tell me where I am on the map because I have
        // rings around me"): the cone and your label are you.
        [_map, _pos, _label, _fill, "left", _msize, false] call FUNC(drawLabel);
    } else {
        // The number alone, no dark box (user, 2026-12-24: "just the numbers
        // on the player will work"), BESIDE his icon, not over it (user,
        // 2026-12-24: "they just need to be next to the player icon, not on
        // top of it").
        [_map, _pos, _label, _textColour, "right", _msize, false] call FUNC(drawLabel);
    };

    // the no-GPS slash: his last report missed for lack of a fix
    if (!_gpsOk) then {
        (_map ctrlMapWorldToScreen _pos) params ["_sx", "_sy"];
        _map drawLine [
            _map ctrlMapScreenToWorld [_sx - _half * pixelW, _sy + _half * pixelH],
            _map ctrlMapScreenToWorld [_sx + _half * pixelW, _sy - _half * pixelH],
            TRACK_SLASH_RGBA
        ];
    };

    // 5. your buddy's star, over the circle's upper left - a fixed pixel
    // offset at every zoom, so it is placed on the screen and turned back
    // into a map position.
    if (_x isEqualTo _buddy) then {
        private _px = _msize * BUDDY_OFFSET;
        private _screen = _map ctrlMapWorldToScreen _pos;
        private _starPos = _map ctrlMapScreenToWorld [(_screen select 0) - _px * pixelW, (_screen select 1) - _px * pixelH];
        _map drawIcon [BUDDY_STAR, BUDDY_RGBA, _starPos, _msize * BUDDY_SIZE, _msize * BUDDY_SIZE, 0, "", 0];
    };

    // 6. wounded: a red + off the circle's lower right, a fixed pixel offset
    // at every zoom like the star.
    if (_wounded) then {
        private _px = _msize * WOUNDED_OFFSET;
        private _screen = _map ctrlMapWorldToScreen _pos;
        private _plusPos = _map ctrlMapScreenToWorld [(_screen select 0) + _px * pixelW, (_screen select 1) + _px * pixelH];
        _map drawIcon [MEMBER_BLANK, WOUNDED_RGBA, _plusPos, 0, 0, 0, WOUNDED_TEXT, LABEL_OUTLINE, _textSize, LABEL_FONT, "center"];
    };
} forEach _members;

[_map, _keyLines] call FUNC(drawMemberKey);
