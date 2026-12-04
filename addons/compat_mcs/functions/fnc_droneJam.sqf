#include "script_component.hpp"
/*
 * Author: YonV
 * What MCS is doing to a drone, for our apps: its public jam state (the
 * server's word - mcs_jamState, or the EW Drone Jammer's EWDJ_jamState) and,
 * for a soft kill, how deep the noise on its picture is (mcs_jamLevel). A
 * drone MCS hard-killed is dead electronics (mcs_hardKilled).
 *
 *   ""      free
 *   "soft"  link disrupted: an AI drone holds and cannot target, a flown one
 *           keeps flying but its picture is static
 *   "hard"  killed
 *
 * Arguments:
 * 0: Drone <OBJECT>
 *
 * Return Value:
 * [state, level 0..1] <ARRAY>
 *
 * Example:
 * ([_uav] call tacbft_compat_mcs_fnc_droneJam) params ["_state", "_level"]
 *
 * Public: Yes
 */

params [["_uav", objNull, [objNull]]];

if (isNull _uav) exitWith {[JAM_FREE, 0]};

private _state = _uav getVariable ["mcs_jamState", JAM_FREE];
if (_state isEqualTo JAM_FREE) then {_state = _uav getVariable ["EWDJ_jamState", JAM_FREE]};
if (_uav getVariable ["mcs_hardKilled", false]) then {_state = JAM_HARD};
if !(_state isEqualType "") then {_state = JAM_FREE};

private _level = _uav getVariable ["mcs_jamLevel", 0];
if !(_level isEqualType 0) then {_level = 0};

[_state, [0, (_level max 0) min 1] select (_state isEqualTo JAM_SOFT)]
