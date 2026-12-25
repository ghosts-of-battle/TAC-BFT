#include "script_component.hpp"
/*
 * Author: YonV
 * Once a second, this player's own warnings (TAC-BFT docs/DESIGN_C2_APP.md,
 * Reports: "warnings stay personal" - each man can cross them), against the
 * measures his squad owns (FUNC(owns)):
 *
 *     near_warn  (LOA)          within the type's range (else WARN_RANGE):
 *                               DO NOT CROSS; crossed: PAST - GO BACK
 *     cross_warn (boundary)     crossed: a warning. A cross_warn type on an
 *                               air layer (the gun-target line) is the
 *                               server's, for aircrews
 *     air_leave  (air corridor) crewing an aircraft, out of the corridor or
 *                               its altitude band after being in it
 *     enter      (objective, assembly area; ground layers) not flying:
 *                               ENTERING, and LEAVING after being in it
 *
 * Reports are the server's (FUNC(srvTick)); in tacbft_c2_reportMode PROMPT the
 * server asks the squad leader (FUNC(promptReport)).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_c2_fnc_tick
 *
 * Public: No
 */

if (!alive player) exitWith {};

private _now = getPosATL player;
private _now2 = [_now # 0, _now # 1];
private _was2 = GVAR(lastPos);
GVAR(lastPos) = _now2;
if (_was2 isEqualTo []) exitWith {};

private _side = side group player;
private _squad = groupId group player;
private _vehicle = vehicle player;
private _flying = _vehicle isNotEqualTo player && {_vehicle isKindOf "Air"};
private _fnc_warn = {[NOTE_TITLE, _this, NOTE_WARN] call EFUNC(notify,notify)};

{
    private _type = _x get "type";
    if (_type isEqualTo "" || {(_x get "side") isNotEqualTo _side} || {!([_x, _squad] call FUNC(owns))}) then {continue};
    private _props = [_type] call EFUNC(bft,measureType);
    private _trigger = _props getOrDefault ["trigger", ""];
    private _id = _x get "id";
    private _shape = _x get "shape";
    private _points = _x get "points";
    private _size = _x get "size";
    private _label = [_x] call FUNC(measureLabel);
    private _inside = GVAR(inside) getOrDefault [_id, false];
    switch (true) do {
        case (_trigger isEqualTo TRIGGER_NEAR_WARN): {
            if ([_was2, _now2, _shape, _points, _size] call EFUNC(bft,shapeCrossed)) then {format ["PAST %1 - GO BACK", _label] call _fnc_warn};
            private _range = _props getOrDefault ["range", 0];
            private _close = ([_now2, _shape, _points, _size] call EFUNC(bft,shapeDistance)) < ([WARN_RANGE, _range] select (_range > 0));
            if (_close && {!_inside}) then {format ["%1 - DO NOT CROSS", _label] call _fnc_warn};
            GVAR(inside) set [_id, _close];
        };
        case (_trigger isEqualTo TRIGGER_CROSS_WARN && {!((_props getOrDefault ["layer", ""]) in LAYERS_AIR)}): {
            if ([_was2, _now2, _shape, _points, _size] call EFUNC(bft,shapeCrossed)) then {format ["CROSSED %1", _label] call _fnc_warn};
        };
        case (_trigger isEqualTo TRIGGER_AIR_LEAVE): {
            (_x getOrDefault ["alt", []]) params [["_floor", -1, [0]], ["_ceiling", -1, [0]]];
            private _in = _flying && {_ceiling < 0 || {(_now # 2) >= _floor && {(_now # 2) <= _ceiling}}}
                && {[_now2, _shape, _points, _size] call EFUNC(bft,shapeContains)};
            if (_flying && _inside && !_in) then {format ["LEAVING %1", _label] call _fnc_warn};
            GVAR(inside) set [_id, _in];
        };
        // A ground area (user, 2026-12-24): entering and leaving it, on foot or
        // in a ground vehicle. The board's AT / CROSSED stay the server's.
        case (_trigger isEqualTo TRIGGER_ENTER && {!((_props getOrDefault ["layer", ""]) in LAYERS_AIR)}): {
            private _in = !_flying && {[_now2, _shape, _points, _size] call EFUNC(bft,shapeContains)};
            if (_in && !_inside) then {format ["ENTERING %1", _label] call _fnc_warn};
            if (!_in && _inside && !_flying) then {format ["LEAVING %1", _label] call _fnc_warn};
            GVAR(inside) set [_id, _in];
        };
        default {};
    };
} forEach ([] call FUNC(measureList));
