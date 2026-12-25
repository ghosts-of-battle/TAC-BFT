#include "script_component.hpp"
/*
 * Author: YonV
 * The track table's tick (docs/DESIGN_BFT_FUNCTIONS.md sections 3 and 4),
 * every TRACK_TICK seconds on a CBA per-frame handler:
 *
 * 1. the link state (FUNC(linkUpdate))
 * 2. samples every due track: one per device carrier, one per crewed vehicle.
 *    Your squad every tickSquad seconds, others every tickOther. A red link
 *    accepts no samples: every track freezes and gains the no-GPS slash.
 * 3. drops tracks with no report for dropAfter minutes
 * 4. rebuilds the draw list (FUNC(drawPrepare))
 *
 * Everything is local: positions are on every client already, so sampling
 * sends nothing. A dead man keeps reporting while he holds a device (README D3).
 * Raises the local CBA event tacbft_bft_tracksChanged when anything changed.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [tacbft_bft_fnc_trackTick, 1] call CBA_fnc_addPerFrameHandler
 *
 * Public: No
 */

if (!GVAR(on) || {isNull ACE_player}) exitWith {};

private _now = CBA_missionTime;
private _link = [_now] call FUNC(linkUpdate);
private _tracks = GVAR(tracks);
private _changed = false;

if (_link isEqualTo LINK_RED) then {
    {
        if ((_y select TRACK_SOURCE) isEqualTo SOURCE_SAMPLER && {_y select TRACK_GPS}) then {
            _y set [TRACK_GPS, false];
            _changed = true;
        };
    } forEach _tracks;
} else {
    private _playerGroup = group ACE_player;
    private _playerSide = side _playerGroup;
    private _godView = GVAR(adminGodView) && GVAR(adminView) && {[ACE_player] call FUNC(isAdmin)};
    private _myCodes = (_playerGroup getVariable [QGVAR(decryptCodes), []]) +
        (_playerGroup getVariable [QGVAR(encryptCodes), [str _playerSide]]);
    private _ownVehicle = vehicle ACE_player;

    // [object, kind, callsign, type] for everything that may report this tick
    private _candidates = [];
    private _taken = createHashMap;
    {
        private _group = _x;
        if (units _group isEqualTo []) then {continue};
        if !([_group, _myCodes, _godView] call FUNC(canRead)) then {continue};

        private _squad = _group isEqualTo _playerGroup;
        private _side = side _group;
        private _kindMan = KIND_FRIENDLY;
        private _callsign = groupId _group;
        private _fuzz = false;
        if (_side isNotEqualTo _playerSide) then {
            _kindMan = [KIND_NEUTRAL, KIND_HOSTILE] select ([_side, _playerSide] call BIS_fnc_sideIsEnemy);
            _fuzz = !_godView && GVAR(fuzzOtherSides);
            if (_fuzz) then {_callsign = str _side};
        };
        private _leader = leader _group;

        {
            private _unit = _x;
            if (_unit isEqualTo ACE_player) then {continue};
            private _veh = vehicle _unit;
            if (_veh isNotEqualTo _unit) then {
                private _vid = hashValue _veh;
                if (_veh isNotEqualTo _ownVehicle
                    && {!(_vid in _taken)}
                    && {(TRACK_VEHICLE_EXCLUDED findIf {_veh isKindOf _x}) < 0}) then {
                    _taken set [_vid, true];
                    private _kindVeh = _kindMan;
                    if (_kindMan isEqualTo KIND_FRIENDLY && {_veh isKindOf "Air"}) then {_kindVeh = KIND_FRIENDLY_AIR};
                    _candidates pushBack [_veh, _kindVeh, _callsign, [[_veh] call FUNC(trackType), TYPE_FALLBACK] select _fuzz];
                };
            };
            // A man on foot is his own track when he carries a device. Mounted,
            // the vehicle reports for him - except in your own squad, which
            // stays one circle per man.
            if (_veh isNotEqualTo _unit && {!_squad}) then {continue};
            if (_veh isEqualTo _unit && {!([_unit] call FUNC(carriesDevice))}) then {continue};
            _taken set [hashValue _unit, true];
            // One label per group, on its leader. Your squad goes by name.
            private _label = [["", _callsign] select (_unit isEqualTo _leader), name _unit] select _squad;
            _candidates pushBack [_unit, [_kindMan, KIND_SQUAD] select _squad, _label, [[_unit] call FUNC(trackType), TYPE_FALLBACK] select _fuzz];
        } forEach units _group;
    } forEach allGroups;

    // README D3: a dead man still holding a device keeps reporting from the body,
    // after the group has let go of him.
    {
        private _object = _y select TRACK_OBJECT;
        if ((_y select TRACK_SOURCE) isNotEqualTo SOURCE_SAMPLER || {isNull _object} || {alive _object} || {_x in _taken}) then {continue};
        if !(_object isKindOf "CAManBase") then {continue};
        if ([_object] call FUNC(carriesDevice)) then {
            _candidates pushBack [_object, _y select TRACK_KIND, _y select TRACK_CALLSIGN, _y select TRACK_TYPE];
        };
    } forEach _tracks;

    {
        _x params ["_object", "_kind", "_callsign", "_type"];
        private _id = hashValue _object;
        private _rec = _tracks getOrDefault [_id, []];
        if (_rec isNotEqualTo [] && {_now < (_rec select TRACK_NEXT)}) then {continue};

        private _interval = [GVAR(tickOther), GVAR(tickSquad)] select (_kind isEqualTo KIND_SQUAD);
        private _pos = getPosATL _object;

        _tracks set [_id, [_id, _kind, _callsign, _pos, getDir _object, _now, true, _type, _object, _now + _interval, SOURCE_SAMPLER,
            false, 1, 0, 0, "", (getPosASL _object) select 2]];
        _changed = true;
    } forEach _candidates;
};

// Dropped: no report for dropAfter minutes (0 keeps them for ever), and at
// once a sampled one whose man or vehicle is gone from the game (user,
// 2026-12-24: "These people are no longer in game. Why are there markers for
// them?").
private _dropAt = [-1, _now - GVAR(dropAfter) * SECONDS_PER_MINUTE] select (GVAR(dropAfter) > 0);
private _gone = [];
{
    if ((_y select TRACK_LAST) < _dropAt || {(_y select TRACK_SOURCE) isEqualTo SOURCE_SAMPLER && {isNull (_y select TRACK_OBJECT)}}) then {_gone pushBack _x};
} forEach _tracks;
if (_gone isNotEqualTo []) then {
    {_tracks deleteAt _x} forEach _gone;
    _changed = true;
};

[_now] call FUNC(drawPrepare);

if (_changed) then {
    [QGVAR(tracksChanged), [count _tracks]] call CBA_fnc_localEvent;
};
