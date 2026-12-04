#include "script_component.hpp"
/*
 * Author: YonV
 * A drone's video frequency as MCS has it (mcs_fnc_droneFreq: its mcs_freq,
 * or the EW Drone Jammer's EWDJ_freq) - one number on every screen, ours and
 * MCS's, since FUNC(freqSync) writes ES's frequency into it.
 *
 * Arguments:
 * 0: Drone <OBJECT>
 *
 * Return Value:
 * MHz, 0 when it has none yet <NUMBER>
 *
 * Example:
 * [_uav] call tacbft_compat_mcs_fnc_droneFreq
 *
 * Public: Yes
 */

params [["_uav", objNull, [objNull]]];

if (isNull _uav || {isNil "mcs_fnc_droneFreq"}) exitWith {0};
[_uav] call mcs_fnc_droneFreq
