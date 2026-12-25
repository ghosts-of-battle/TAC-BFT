#include "script_component.hpp"
/*
 * Author: YonV
 * What a screen shows now, zone by zone (docs/DESIGN_WATCH.md section 5,
 * wristScreenData; zones as section 3b and the mockup's screens), from the
 * track table, the link state and the nets - the watch never samples on its
 * own.
 *
 * | Screen | label      | main          | second / third    | accent                        | also          |
 * |--------|------------|---------------|-------------------|-------------------------------|---------------|
 * | Time   |            | time (L or Z) | DTG / grid        | HDG                           |               |
 * | Squad  |            |               |                   | nearest, distance, linked     | radar, range  |
 * | Nav    |            | distance      | waypoint name     | BRG, time to go               | arrow         |
 * | HALO   | ALT        | altitude      | descent rate      | OPEN n s, then PULL           | arc           |
 * | Dive   | DEPTH      | depth         | time under        | HDG, rising or sinking rate   |               |
 * | Net    | ACTIVE NET | active net    |                   | who is talking                | other nets    |
 *
 * Arguments:
 * 0: Screen id <STRING>
 *
 * Return Value:
 * Zones <HASHMAP>: "label", "main", "second", "third", "accent", "range"
 * (strings, missing = not shown), "dots" [[dx, dy, RGB, alpha, role], ...]
 * with dx, dy in -1..1, "arrow" [relative bearing], "arc" [fraction 0-1],
 * "nets" [[text, talking, muted], ...]
 *
 * Example:
 * ["time"] call tacbft_wrist_fnc_screenData
 *
 * Public: No
 */

params [["_screen", SCREEN_TIME, [""]]];

private _unit = ACE_player;
private _heading = getDir _unit;
private _hdg = format ["HDG %1", [round _heading % FULL_TURN, 3] call CBA_fnc_formatNumber];
private _pos = getPosASL _unit;

private _fnc_unitName = {
    params ["_units"];
    ["m", "ft"] select (_units isEqualTo UNITS_FEET)
};
private _fnc_inUnits = {
    params ["_metres", "_units"];
    [_metres, _metres * FEET_PER_METRE] select (_units isEqualTo UNITS_FEET)
};

private _out = createHashMap;

switch (_screen) do {
    case SCREEN_TIME: {
        private _offset = [GVAR(localOffset), 0] select GVAR(zulu);
        private _t = (dayTime + _offset + HOURS_PER_DAY) % HOURS_PER_DAY;
        private _hh = floor _t;
        private _mm = floor ((_t - _hh) * MINUTES_PER_HOUR);
        _out set [ZONE_MAIN, format ["%1:%2", [_hh, 2] call CBA_fnc_formatNumber, [_mm, 2] call CBA_fnc_formatNumber]];

        // The date-time group is Zulu, as TAC//MSG writes it.
        private _zh = floor dayTime;
        private _zm = floor ((dayTime - _zh) * MINUTES_PER_HOUR);
        _out set [ZONE_SECOND, format ["%1%2%3Z %4",
            [date select 2, 2] call CBA_fnc_formatNumber, [_zh, 2] call CBA_fnc_formatNumber,
            [_zm, 2] call CBA_fnc_formatNumber, MONTHS select ((date select 1) - 1)]];

        private _g = mapGridPosition _pos;
        private _half = floor (count _g / 2);
        private _grid = format ["%1 %2", _g select [0, _half], _g select [_half]];
        _out set [ZONE_THIRD, _grid];
        _out set [ZONE_ACCENT, _hdg];
    };

    case SCREEN_SQUAD: {
        private _ranges = SQUAD_RANGES;
        private _range = [_ranges select (GVAR(rangeIndex) max 0), GVAR(squadRange)] select (GVAR(rangeIndex) isEqualTo OPTION_SETTING);
        private _tracks = missionNamespace getVariable [QEGVAR(bft,tracks), createHashMap];
        private _fade = (missionNamespace getVariable [QEGVAR(bft,staleFade), PERCENT]) / PERCENT;
        private _teams = TEAM_COLOURS;
        private _roles = !isNil QEFUNC(tacpad,roleShort);
        private _members = (units group _unit) - [_unit];
        private _dots = [];
        private _linked = 0;
        private _nearest = [];
        {
            private _rec = _tracks getOrDefault [hashValue _x, []];
            if (_rec isEqualTo []) then {continue};
            private _state = [_rec] call EFUNC(bft,trackState);
            if (_state isEqualTo BFT_STATE_DROPPED) then {continue};
            if (_state isEqualTo BFT_STATE_LIVE) then {_linked = _linked + 1};
            private _rel = (_rec select BFT_TRACK_POS) vectorDiff _pos;
            private _dist = vectorMagnitude [_rel select 0, _rel select 1, 0];
            if (_nearest isEqualTo [] || {_dist < (_nearest select 1)}) then {_nearest = [_x, _dist]};
            private _r = (_dist / _range) min 1;
            private _angle = ((_rel select 0) atan2 (_rel select 1)) - _heading;
            private _role = ["", ([_x] call OPTFUNC(tacpad,roleShort)) select [0, ROLE_CHARS]] select _roles;
            _dots pushBack [
                _r * sin _angle, -_r * cos _angle,
                _teams getOrDefault [assignedTeam _x, _teams get "MAIN"],
                [1, _fade] select (_state isEqualTo BFT_STATE_STALE),
                _role
            ];
        } forEach _members;
        _out set ["dots", _dots];
        _out set [ZONE_RANGE, format ["%1 m", _range]];
        if (_nearest isNotEqualTo []) then {
            _nearest params ["_who", "_dist"];
            _out set [ZONE_ACCENT, format ["%1%2%3 m%2%4/%5", toUpper name _who, SEP, round _dist, _linked, count _members]];
        };
    };

    case SCREEN_NAV: {
        private _targets = [] call FUNC(waypoints);
        if (_targets isEqualTo []) exitWith {
            _out set [ZONE_SECOND, "NO WAYPOINT"];
        };
        (_targets select (GVAR(navIndex) % count _targets)) params ["_name", "_at"];
        private _bearing = (_pos getDir _at + FULL_TURN) % FULL_TURN;
        private _dist = _pos distance2D _at;
        private _speed = (speed vehicle _unit) / KMH_PER_MS;
        _out set [ZONE_MAIN, [format ["%1 m", round _dist], format ["%1 km", (round (_dist / KM * TENTHS)) / TENTHS]] select (_dist >= KM)];
        _out set [ZONE_SECOND, _name];
        _out set [ZONE_ACCENT, format ["BRG %1%2%3 min",
            [round _bearing % FULL_TURN, 3] call CBA_fnc_formatNumber, SEP,
            [NO_VALUE, str round (_dist / _speed / SECONDS_PER_MINUTE)] select (_speed >= MOVING_MS)]];
        _out set ["arrow", [(_bearing - _heading + FULL_TURN) % FULL_TURN]];
    };

    case SCREEN_HALO: {
        private _veh = vehicle _unit;
        private _mode = [GVAR(haloAlt), GVAR(haloAltitude)] select (GVAR(haloAlt) isEqualTo OPTION_SETTING);
        private _units = GVAR(units);
        private _agl = (getPos _veh) select 2;
        private _alt = [_agl, (getPosASL _veh) select 2] select (_mode isEqualTo ALT_ASL);
        private _vz = (velocity _veh) select 2;
        _out set [ZONE_LABEL, format ["ALT %1 %2", [_units] call _fnc_unitName, ["AGL", "ASL"] select (_mode isEqualTo ALT_ASL)]];
        _out set [ZONE_MAIN, str round ([_alt, _units] call _fnc_inUnits)];
        _out set [ZONE_SECOND, format ["%1 %2/s", round ([_vz, _units] call _fnc_inUnits), [_units] call _fnc_unitName]];
        // Falling free: the seconds to the opening height, then PULL.
        if (!(_veh isKindOf "ParachuteBase") && {_vz < FREEFALL_VZ}) then {
            private _left = (_agl - GVAR(openHeight)) / (-_vz);
            _out set [ZONE_ACCENT, ["PULL", format ["OPEN %1 s", round _left]] select (_left > 0)];
        };
        // The arc empties from where the fall began down to the opening height.
        if (GVAR(haloFrom) > GVAR(openHeight)) then {
            _out set ["arc", [0 max (((_agl - GVAR(openHeight)) / (GVAR(haloFrom) - GVAR(openHeight))) min 1)]];
        };
    };

    case SCREEN_DIVE: {
        private _units = [GVAR(diveUnits), GVAR(units)] select (GVAR(diveUnits) isEqualTo OPTION_SETTING);
        private _depth = (-((getPosASLW _unit) select 2)) max 0;
        private _under = [0, CBA_missionTime - GVAR(diveSince)] select (GVAR(diveSince) >= 0);
        private _vz = (velocity vehicle _unit) select 2;
        _out set [ZONE_LABEL, format ["DEPTH %1", [_units] call _fnc_unitName]];
        _out set [ZONE_MAIN, ([_depth, _units] call _fnc_inUnits) toFixed 1];
        _out set [ZONE_SECOND, format ["%1 under", [_under, "MM:SS"] call BIS_fnc_secondsToString]];
        _out set [ZONE_ACCENT, format ["%1%2%3 %4", _hdg, SEP, ["sinking", "rising"] select (_vz >= 0), (abs ([_vz, _units] call _fnc_inUnits)) toFixed 1]];
    };

    case SCREEN_NET: {
        private _nets = [] call EFUNC(common,netState);
        private _active = _nets findIf {_x param [NET_STATE_ACTIVE, false]};
        _out set [ZONE_LABEL, "ACTIVE NET"];
        if (_active < 0) exitWith {
            _out set [ZONE_MAIN, "NO NET"];
        };
        private _rows = [];
        {
            _x params ["", ["_name", "", [""]], "", "", ["_muted", false, [false]], "", "", ["_talkers", [], [[]]]];
            private _text = format ["%1 %2", _forEachIndex + 1, toUpper _name];
            if (_forEachIndex isEqualTo _active) then {
                _out set [ZONE_MAIN, _text];
                private _who = (_talkers apply {_x param [0, objNull]}) select {!isNull _x};
                if (_who isNotEqualTo []) then {
                    private _first = _who select 0;
                    _out set [ZONE_ACCENT, format ["%1 talking", [toUpper name _first, "YOU"] select (_first isEqualTo _unit)]];
                };
            } else {
                _rows pushBack [_text, _talkers isNotEqualTo [], _muted];
            };
        } forEach _nets;
        _out set ["nets", _rows select [0, NET_ROWS]];
    };
};

_out
