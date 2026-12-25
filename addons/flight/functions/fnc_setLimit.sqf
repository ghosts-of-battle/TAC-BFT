#include "script_component.hpp"
/*
 * Author: YonV
 * Steps an aircraft's JOKER or BINGO up or down, for its whole crew. BINGO stays
 * at or under JOKER: the one pressed moves the other along.
 *
 * Arguments:
 * 0: Aircraft <OBJECT>
 * 1: 0 for JOKER, 1 for BINGO <NUMBER>
 * 2: Up or down: 1 or -1 <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_vehicle, 0, -1] call tacbft_flight_fnc_setLimit
 *
 * Public: No
 */

params [["_vehicle", objNull, [objNull]], ["_which", 0, [0]], ["_step", 0, [0]]];
if (isNull _vehicle) exitWith {};

private _limits = +([_vehicle] call FUNC(limits));
// In whole steps, so a setting of 33 % steps to 35 and not to 38.
private _next = (round ((_limits select _which) / LIMIT_STEP) + _step) * LIMIT_STEP;
_next = (_next max LIMIT_MIN) min LIMIT_MAX;
_limits set [_which, _next];
if (_which isEqualTo 0) then {
    _limits set [1, (_limits select 1) min _next];
} else {
    _limits set [0, (_limits select 0) max _next];
};
_vehicle setVariable [QGVAR(limits), _limits, true];
