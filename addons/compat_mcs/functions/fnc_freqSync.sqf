#include "script_component.hpp"
/*
 * Author: YonV
 * Server: one frequency per drone. A drone our ES hears on the video band (an
 * emitter of the last DF tick, tacbft_ew_lastEmitters, whose object is a UAV
 * and whose bands hold VIDEO) is on the frequency EW gives that track
 * (tacbft_ew_fnc_trackMhz - the same number the INTERCEPT list and a targeted
 * jammer use). That number goes into the drone's mcs_freq, public, so MCS's
 * Intercept, Spectrum and Radar show it and its targeted jamming sits on it.
 *
 * MCS hands a frequency only to a drone that has none (mcs_fnc_serverTick:
 * mcs_fnc_assignFreq when mcs_fnc_droneFreq is 0), so a drone we set keeps
 * ours; one ES does not hear keeps MCS's. With the EW Drone Jammer mod loaded
 * MCS reads that mod's EWDJ_freq instead (mcs_ewdj) and this stands aside.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_compat_mcs_fnc_freqSync
 *
 * Public: No
 */

if (!isServer || {isNil QEFUNC(ew,trackMhz)}) exitWith {};
if (missionNamespace getVariable ["mcs_ewdj", false]) exitWith {};

{
    private _obj = _y getOrDefault ["object", objNull];
    if (isNull _obj || {!unitIsUAV _obj} || {!(VIDEO_BAND in (_y getOrDefault ["bands", []]))}) then {continue};

    private _mhz = [createHashMapFromArray [["band", VIDEO_BAND], ["emitter", _x]]] call EFUNC(ew,trackMhz);
    if (_mhz <= 0) then {continue};
    if ((_obj getVariable ["mcs_freq", 0]) isNotEqualTo _mhz) then {
        _obj setVariable ["mcs_freq", _mhz, true];
    };
} forEach (missionNamespace getVariable [QEGVAR(ew,lastEmitters), createHashMap]);
