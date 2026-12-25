#include "script_component.hpp"
/*
 * Author: YonV
 * The watch on the aircraft the player crews, once a second. Every crew member's
 * machine measures the fuel burn; the one who reports for the aircraft
 * (FUNC(crewLead)) keeps what it is doing and sends its reports (FUNC(report)).
 *
 * WHAT IT KEEPS is on the aircraft and shared, so the crew and the air board read
 * the same, and a new reporter goes on where the last one stopped: its status,
 * since when it is on station, its weapons in a word, its tasking, where it took
 * off, and which reports it has made (GVAR(said)). A report is made once: JOKER
 * and BINGO again after the fuel has been back over them, WINCHESTER after a
 * rearm, DAMAGED after a repair.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_flight_fnc_tick
 *
 * Public: No
 */

private _vehicle = [] call FUNC(aircraft);
if (isNull _vehicle || {!alive _vehicle}) exitWith {};
[_vehicle] call FUNC(burn);
if (([_vehicle] call FUNC(crewLead)) isNotEqualTo player) exitWith {};

// Shared only when it changed.
private _fnc_keep = {
    params ["_name", "_value"];
    if ((_vehicle getVariable [_name, objNull]) isNotEqualTo _value) then {_vehicle setVariable [_name, _value, true]};
};
private _said = +(_vehicle getVariable [QGVAR(said), []]);
private _now = CBA_missionTime;
private _pos = getPosATL _vehicle;
private _status = _vehicle getVariable [QGVAR(status), ""];

// --- up or down ----------------------------------------------------------------
private _up = !isTouchingGround _vehicle && {((ASLToAGL getPosASL _vehicle) # 2) > AIR_MIN_M};
private _flying = _status isNotEqualTo STATUS_GROUND;
if (_status isEqualTo "") then {
    // First look: as it is found, nothing to report.
    _flying = _up;
    _status = [STATUS_GROUND, STATUS_ROUTE] select _up;
    [QGVAR(home), _pos] call _fnc_keep;
};
if (_up isEqualTo _flying) then {
    _vehicle setVariable [QGVAR(turned), _now];
} else {
    if (_now - (_vehicle getVariable [QGVAR(turned), _now]) < AIR_HOLD) exitWith {};
    _flying = _up;
    if (_up) then {
        _status = STATUS_ROUTE;
        [QGVAR(home), _pos] call _fnc_keep;
        // NO WHEELS UP MESSAGE (user, 2026-12-24: "I don't want any automatic
        // flight messages saying wheels up"): the air board's line only.
        _vehicle setVariable [QGVAR(last), [WORD_WHEELS_UP, dayTime], true];
    } else {
        _status = STATUS_GROUND;
        [_vehicle, REPORT_DOWN, "WHEELS DOWN", [_pos] call FUNC(place)] call FUNC(report);
    };
};

// --- the fuel ------------------------------------------------------------------
private _fuel = fuel _vehicle;
([_vehicle] call FUNC(limits)) params ["_joker", "_bingo"];
private _fuelText = format ["FUEL %1%2", round (_fuel * PERCENT), "%"];
if (_fuel > _joker + LIMIT_AGAIN) then {_said = _said - [REPORT_JOKER]};
if (_fuel > _bingo + LIMIT_AGAIN) then {_said = _said - [REPORT_BINGO]};
if (_fuel <= _bingo && {!(REPORT_BINGO in _said)}) then {
    // Past both at once is BINGO alone.
    _said append [REPORT_JOKER, REPORT_BINGO];
    [_vehicle, REPORT_BINGO, "BINGO", _fuelText] call FUNC(report);
};
if (_fuel <= _joker && {!(REPORT_JOKER in _said)}) then {
    _said pushBack REPORT_JOKER;
    [_vehicle, REPORT_JOKER, "JOKER", _fuelText] call FUNC(report);
};

// --- the weapons, the damage and the tasking: every few seconds --------------------
([_vehicle] call FUNC(task)) params ["_task"];
GVAR(ticks) = GVAR(ticks) + 1;
if (GVAR(ticks) mod SLOW_EVERY isEqualTo 0) then {
    ([_vehicle] call FUNC(arms)) params ["_arms"];
    [QGVAR(armsWord), _arms] call _fnc_keep;
    if (_arms isNotEqualTo ARMS_OUT) then {_said = _said - [REPORT_WINCHESTER]};
    if (_arms isEqualTo ARMS_OUT && {!(REPORT_WINCHESTER in _said)}) then {
        _said pushBack REPORT_WINCHESTER;
        [_vehicle, REPORT_WINCHESTER, "WINCHESTER"] call FUNC(report);
    };

    private _red = ([_vehicle] call EFUNC(devices,vehicleDamage)) select {(_x # 1) >= DAMAGE_RED} apply {_x # 0};
    private _new = _red select {!((DAMAGE_SAID + _x) in _said)};
    _said = (_said select {(_x find DAMAGE_SAID) isNotEqualTo 0}) + (_red apply {DAMAGE_SAID + _x});
    if (_new isNotEqualTo []) then {[_vehicle, REPORT_DAMAGED, "DAMAGED", _new joinString ", "] call FUNC(report)};

    [QGVAR(task), [toUpper (_task getOrDefault ["subject", ""]), _task getOrDefault ["anchorPos", []]]] call _fnc_keep;
};

// --- on station ------------------------------------------------------------------
private _since = (_vehicle getVariable [QGVAR(station), []]) param [0, -1];
private _on = _since >= 0;
if (_flying && _status isNotEqualTo STATUS_RTB) then {
    private _reach = ([STATION_HELI_M, STATION_PLANE_M] select (_vehicle isKindOf "Plane")) * ([1, STATION_LEAVE_K] select _on);
    private _where = "";
    private _anchor = _task getOrDefault ["anchorPos", []];
    if ((_task getOrDefault ["templateId", ""]) in STATION_CARDS && {count _anchor >= 2} && {_pos distance2D _anchor < _reach}) then {
        _where = toUpper (_task getOrDefault ["subject", ""]);
    };
    if (_where isEqualTo "") then {
        private _side = side group player;
        private _areas = ([] call EFUNC(c2,measureList)) select {
            (_x get "side") isEqualTo _side && {(_x get "type") in STATION_MEASURES}
            && {[[_pos # 0, _pos # 1], _x get "shape", _x get "points", _x get "size"] call EFUNC(bft,shapeContains)}
        };
        if (_areas isNotEqualTo []) then {_where = [_areas # 0] call EFUNC(c2,measureLabel)};
    };
    if (_where isNotEqualTo "" && !_on) then {
        private _thread = (EGVAR(messaging,cache) getOrDefault [_task getOrDefault ["threadId", ""], []]) param [1, []];
        private _asked = (createHashMapFromArray (([_thread] call EFUNC(messaging,currentOrder)) # 1)) getOrDefault [STATION_MINUTES, 0];
        if !(_asked isEqualType 0) then {_asked = 0};
        if ((_task getOrDefault ["templateId", ""]) isEqualTo AIR_CARD_CAS) then {_asked = 0};
        _status = STATUS_STATION;
        _vehicle setVariable [QGVAR(station), [_now, _asked], true];
        [_vehicle, REPORT_STATION, STATUS_STATION, _where] call FUNC(report);
    };
    if (_where isEqualTo "" && _on) then {
        _status = STATUS_ROUTE;
        _vehicle setVariable [QGVAR(station), [], true];
    };
} else {
    if (_on) then {_vehicle setVariable [QGVAR(station), [], true]};
};

// --- going home --------------------------------------------------------------------
private _home = _vehicle getVariable [QGVAR(home), _pos];
private _done = REPORT_BINGO in _said || {REPORT_WINCHESTER in _said};
if (_flying && _done && _status isNotEqualTo STATUS_RTB && {_pos distance2D _home > RTB_FROM_M}) then {
    private _off = abs ((((_pos getDir _home) - getDir _vehicle + HALF_TURN + DEG_FULL) mod DEG_FULL) - HALF_TURN);
    if (_off > RTB_ANGLE) exitWith {_vehicle setVariable [QGVAR(homeward), nil]};
    private _from = _vehicle getVariable [QGVAR(homeward), -1];
    if (_from < 0) exitWith {_vehicle setVariable [QGVAR(homeward), _now]};
    if (_now - _from < RTB_HOLD) exitWith {};
    _vehicle setVariable [QGVAR(homeward), nil];
    _status = STATUS_RTB;
    [_vehicle, REPORT_RTB, STATUS_RTB, _fuelText] call FUNC(report);
};

[QGVAR(status), _status] call _fnc_keep;
[QGVAR(said), _said] call _fnc_keep;
