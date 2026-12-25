#include "script_component.hpp"
/*
 * Author: YonV
 * An aircraft's JOKER and BINGO fuel. The crew shares them: what was set in
 * STATE for this aircraft (FUNC(setLimit)), else the player's own settings.
 *
 * Arguments:
 * 0: Aircraft <OBJECT>
 *
 * Return Value:
 * [joker, bingo], shares of a full tank <ARRAY>
 *
 * Example:
 * ([_vehicle] call tacbft_flight_fnc_limits) params ["_joker", "_bingo"]
 *
 * Public: Yes
 */

params [["_vehicle", objNull, [objNull]]];

_vehicle getVariable [QGVAR(limits), [GVAR(joker), GVAR(bingo)]]
