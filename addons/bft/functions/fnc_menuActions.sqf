#include "script_component.hpp"
/*
 * Author: YonV
 * The actions a track's icon menu offers (DESIGN_BFT_UI.md section 8).
 *
 *   Friendly: MESSAGE, TUNE RADIO, SET WAYPOINT, SET PATH, RANGE LINE, LOCK,
 *             DETAILS. MESSAGE is greyed on an aircraft with no player in the
 *             pilot or copilot seat.
 *   Enemy:    MARKER, TARGET NUMBER, CALL FOR FIRE, CAS, RANGE LINE, CLEAR,
 *             DETAILS. MARKER and CLEAR only on a reported track.
 *   Runway, helipad (section 8.4): SET WAYPOINT, RANGE LINE, SEND AS LZ
 *             (helipads, with messaging), DETAILS.
 *
 * Without messaging, MESSAGE, CALL FOR FIRE and CAS are left out; TUNE RADIO
 * only with the suite voice. CALL FOR FIRE and CAS are open to everyone:
 * TAC-BFT has no roles (user, 2026-12-20).
 *
 * Arguments:
 * 0: Hit [id, kind, object, pos] <ARRAY>
 *
 * Return Value:
 * [[action, label, enabled], ...] <ARRAY>
 *
 * Example:
 * [_hit] call tacbft_bft_fnc_menuActions
 *
 * Public: No
 */

params [["_hit", [], [[]]]];
_hit params [["_id", ""], ["_kind", ""], ["_object", objNull]];

private _labels = ACT_LABELS;
private _messaging = !isNil QEFUNC(tacpad,composeOpen) && {!isNil QEFUNC(messaging,submit)};
private _out = [];

if (_kind in KINDS_TERRAIN) exitWith {
    private _more = ACT_LABELS_MORE;
    {
        if (_x isEqualTo ACT_LZ && {_kind isNotEqualTo KIND_HELIPAD || !_messaging}) then {continue};
        _out pushBack [_x, _labels getOrDefault [_x, _more getOrDefault [_x, toUpper _x]], true];
    } forEach ACTS_TERRAIN;
    _out
};

if (_kind in [KIND_SQUAD, KIND_FRIENDLY, KIND_FRIENDLY_AIR]) exitWith {
    private _voice = !isNil QEFUNC(common,netSystem) && {([] call EFUNC(common,netSystem)) isEqualTo NET_SYSTEM_VOICE};
    {
        private _act = _x;
        if (_act isEqualTo ACT_MESSAGE && !_messaging) then {continue};
        if (_act isEqualTo ACT_TUNE && !_voice) then {continue};
        private _enabled = true;
        if (_act isEqualTo ACT_MESSAGE && _kind isEqualTo KIND_FRIENDLY_AIR && !isNull _object) then {
            _enabled = ([driver _object, _object turretUnit [0]] findIf {isPlayer _x}) > -1;
        };
        _out pushBack [_act, _labels get _act, _enabled];
    } forEach ACTS_FRIENDLY;
    _out
};

private _reported = (([_id] call FUNC(trackById)) param [TRACK_SOURCE, ""]) isEqualTo SOURCE_PERSON;
{
    private _act = _x;
    if (_act in [ACT_MARKER, ACT_CLEAR] && !_reported) then {continue};
    if (_act in [ACT_CFF, ACT_CAS] && !_messaging) then {continue};
    _out pushBack [_act, _labels get _act, true];
} forEach ACTS_ENEMY;
_out
