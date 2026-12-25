#include "script_component.hpp"
/*
 * Author: YonV
 * The server's second (TAC-BFT docs/DESIGN_C2_APP.md, Server tick). Replaces
 * every player checking for himself: once per squad on each board, once per
 * crewed aircraft.
 *
 * 1. A board for every side with a player on it; the rows refreshed
 *    (FUNC(boardRows)).
 * 2. Per squad on a board, the reporter (FUNC(reporter)) - the leader alive
 *    and awake, else the next man - and his last and current position.
 * 3. Per board column - the squad's own pick in it, else the column's
 *    (FUNC(squadKeys)) - the squad owns (FUNC(owns)) - another squad's or
 *    platoon's measure is N/A - the type's trigger (CfgTacbftMeasures):
 *
 *      cross, cross_warn, near_warn  within tacbft_c2_nearRange: AT;
 *                                    crossed (tacbft_bft_fnc_shapeCrossed):
 *                                    CROSSED
 *      enter, near                   inside the shape, or within the type's
 *                                    range (else nearRange) of a point: AT;
 *                                    out again after AT: CROSSED
 *      a map marker column           within nearRange: AT; out: CROSSED
 *
 *    An altitude band counts only inside the band (getPosATL). A status set
 *    by hand is never overwritten (FUNC(srvSetStatus)). A reportable trigger
 *    (the type's reportable; a marker's AT) is a report (FUNC(srvReport),
 *    tacbft_c2_reportMode). A gun-target line is the aircrews' alone.
 * 4. Per crewed aircraft: the air_enter types (entered) and the cross_warn
 *    types on an air layer (the gun-target line, crossed) of its side that
 *    its commander's squad owns, inside their altitude band - a warning to
 *    the crew (FUNC(airWarn)). The corridor's air_leave is each man's own,
 *    in FUNC(tick).
 * 5. Each board published when it changed (FUNC(srvBoardPublish)).
 *
 * Distance is not worked out here: each tablet does it from the BFT tracks.
 *
 * Arguments:
 * None (a CBA per-frame handler)
 *
 * Return Value:
 * None
 *
 * Example:
 * [tacbft_c2_fnc_srvTick, 1] call CBA_fnc_addPerFrameHandler
 *
 * Public: No
 */

if (!isServer) exitWith {};

private _range = GVAR(nearRange);

// --- 1. a board for every side with a player ---------------------------------
{
    if !(_x isKindOf "HeadlessClient_F") then {[side group _x] call FUNC(srvBoard)};
} forEach allPlayers;

// One trigger event: the cell set, and the report when it is one.
private _fnc_event = {
    params ["_side", "_squad", "_key", "_status", "_reporter", "_label", "_report"];
    if ([_side, _squad, _key, _status, "", false] call FUNC(srvSetStatus) && _report) then {
        private _line = [_squad, [_status] call FUNC(statusText), _label, getPosATL _reporter] call FUNC(reportLine);
        [_side, _squad, _line, _reporter, true] call FUNC(srvReport);
    };
};

// --- 2 and 3. the squads against their board's columns -----------------------
{
    private _side = [_x, sideUnknown] call EFUNC(common,sideFromText);
    private _board = _y;
    _board set ["rows", [_side] call FUNC(boardRows)];
    private _cells = _board get "status";
    {
        private _squad = _x;
        private _reporter = [[_side, _squad] call FUNC(squadGroup)] call FUNC(reporter);
        if (isNull _reporter) then {continue};
        private _now = getPosATL _reporter;
        private _now2 = [_now # 0, _now # 1];
        private _state = GVAR(squadState) getOrDefault [format [CELL_KEY, _x, _side], createHashMap, true];
        private _was2 = _state getOrDefault ["pos", []];
        _state set ["pos", _now2];
        private _inside = _state getOrDefault ["inside", createHashMap, true];
        if (_was2 isEqualTo []) then {continue};

        {
            private _key = _x;
            if (_key isEqualTo "") then {continue};
            private _entry = _cells getOrDefault [format [CELL_KEY, _squad, _key], []];
            if (_entry param [3, false]) then {continue};
            private _current = _entry param [0, ""];
            private _wasIn = _inside getOrDefault [_key, false];

            // A map marker: a point, AT within nearRange.
            if ((_key find MARKER_KEY) isEqualTo 0) then {
                private _marker = [_key select [count MARKER_KEY]] call FUNC(markerGet);
                if (_marker isEqualTo []) then {continue};
                _marker params ["_label", "_markerPos"];
                private _in = (_now2 distance2D _markerPos) < _range;
                _inside set [_key, _in];
                if (_in && {!_wasIn}) then {[_side, _squad, _key, STATUS_AT, _reporter, _label, true] call _fnc_event};
                if (!_in && _wasIn && _current isEqualTo STATUS_AT) then {[_side, _squad, _key, STATUS_CROSSED, _reporter, _label, false] call _fnc_event};
                continue;
            };

            private _measure = GVAR(measures) getOrDefault [_key, createHashMap];
            if ((_measure getOrDefault ["type", ""]) isEqualTo "") then {continue};
            if !([_measure, _squad] call FUNC(owns)) then {
                if (_entry isEqualTo []) then {[_side, _squad, _key, STATUS_NA, "", false] call FUNC(srvSetStatus)};
                continue;
            };
            // Owned again after an owner change: the automatic N/A goes.
            if (_current isEqualTo STATUS_NA) then {[_side, _squad, _key, "", "", false] call FUNC(srvSetStatus)};

            private _props = [_measure get "type"] call EFUNC(bft,measureType);
            private _trigger = _props getOrDefault ["trigger", ""];
            private _reportable = (_props getOrDefault ["reportable", 0]) isEqualTo 1;
            private _shape = _measure get "shape";
            private _points = _measure get "points";
            private _size = _measure get "size";
            private _label = [_measure] call FUNC(measureLabel);
            (_measure getOrDefault ["alt", []]) params [["_floor", -1, [0]], ["_ceiling", -1, [0]]];
            private _inBand = _ceiling < 0 || {(_now # 2) >= _floor && {(_now # 2) <= _ceiling}};

            switch (true) do {
                case (_trigger isEqualTo TRIGGER_CROSS_WARN && {(_props getOrDefault ["layer", ""]) in LAYERS_AIR}): {};
                case (_trigger in TRIGGERS_LINE): {
                    private _near = ([_now2, _shape, _points, _size] call EFUNC(bft,shapeDistance)) < _range;
                    if (_near && {!(_current in [STATUS_AT, STATUS_CROSSED])}) then {
                        [_side, _squad, _key, STATUS_AT, _reporter, _label, false] call _fnc_event;
                    };
                    if ([_was2, _now2, _shape, _points, _size] call EFUNC(bft,shapeCrossed)) then {
                        [_side, _squad, _key, STATUS_CROSSED, _reporter, _label, _reportable] call _fnc_event;
                    };
                };
                case (_trigger in [TRIGGER_ENTER, TRIGGER_NEAR]): {
                    private _in = _inBand && {
                        if (_trigger isEqualTo TRIGGER_NEAR && _shape isEqualTo SHAPE_POINT) then {
                            private _typeRange = _props getOrDefault ["range", 0];
                            [_now2, SHAPE_POINT, _points, [_range, _typeRange] select (_typeRange > 0)] call EFUNC(bft,shapeContains)
                        } else {
                            [_now2, _shape, _points, _size] call EFUNC(bft,shapeContains)
                        }
                    };
                    _inside set [_key, _in];
                    if (_in && {!_wasIn}) then {[_side, _squad, _key, STATUS_AT, _reporter, _label, _reportable] call _fnc_event};
                    if (!_in && _wasIn && _current isEqualTo STATUS_AT) then {[_side, _squad, _key, STATUS_CROSSED, _reporter, _label, false] call _fnc_event};
                };
                default {};
            };
        } forEach ([_board, _squad] call FUNC(squadKeys));
    } forEach (_board get "rows");
} forEach GVAR(boards);

// --- 4. aircraft against the air measures --------------------------------------
private _airMeasures = (values GVAR(measures)) select {
    private _props = [_x getOrDefault ["type", ""]] call EFUNC(bft,measureType);
    private _trigger = _props getOrDefault ["trigger", ""];
    _trigger isEqualTo TRIGGER_AIR_ENTER
        || {_trigger isEqualTo TRIGGER_CROSS_WARN && {(_props getOrDefault ["layer", ""]) in LAYERS_AIR}}
};
if (_airMeasures isNotEqualTo []) then {
    {
        private _vehicle = _x;
        private _crew = (crew _vehicle) select {isPlayer _x && {alive _x}};
        if (_crew isEqualTo []) then {
            _vehicle setVariable [QGVAR(airPos), nil];
            continue;
        };
        private _commander = effectiveCommander _vehicle;
        private _side = side group _commander;
        private _squad = groupId group _commander;
        private _now = getPosATL _vehicle;
        private _now2 = [_now # 0, _now # 1];
        private _was2 = _vehicle getVariable [QGVAR(airPos), []];
        _vehicle setVariable [QGVAR(airPos), _now2];
        private _inside = _vehicle getVariable [QGVAR(airInside), createHashMap];
        _vehicle setVariable [QGVAR(airInside), _inside];
        {
            if ((_x get "side") isNotEqualTo _side || {!([_x, _squad] call FUNC(owns))}) then {continue};
            private _id = _x get "id";
            (_x getOrDefault ["alt", []]) params [["_floor", -1, [0]], ["_ceiling", -1, [0]]];
            private _inBand = _ceiling < 0 || {(_now # 2) >= _floor && {(_now # 2) <= _ceiling}};
            private _trigger = ([_x get "type"] call EFUNC(bft,measureType)) getOrDefault ["trigger", ""];
            private _shape = _x get "shape";
            private _points = _x get "points";
            private _size = _x get "size";
            if (_trigger isEqualTo TRIGGER_CROSS_WARN) then {
                if (_inBand && {_was2 isNotEqualTo []} && {[_was2, _now2, _shape, _points, _size] call EFUNC(bft,shapeCrossed)}) then {
                    [format ["CROSSING %1", [_x] call FUNC(measureLabel)]] remoteExecCall [QFUNC(airWarn), _crew];
                };
                continue;
            };
            private _in = _inBand && {[_now2, _shape, _points, _size] call EFUNC(bft,shapeContains)};
            if (_in && {!(_inside getOrDefault [_id, false])}) then {
                [format ["ENTERING %1", [_x] call FUNC(measureLabel)]] remoteExecCall [QFUNC(airWarn), _crew];
            };
            _inside set [_id, _in];
        } forEach _airMeasures;
    } forEach (vehicles select {_x isKindOf "Air" && {alive _x}});
};

// --- 5. the boards that changed --------------------------------------------------
{
    [[_x, sideUnknown] call EFUNC(common,sideFromText)] call FUNC(srvBoardPublish);
} forEach (keys GVAR(boards));
