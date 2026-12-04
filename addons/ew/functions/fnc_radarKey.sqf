#include "script_component.hpp"
/*
 * Author: YonV
 * Client: what the RADAR tab shows, in steps, for the EW app's redraw key
 * (FUNC(appSeen)): each mast's name, state, range and distance, each track's
 * identity, friend-or-foe, jam state, MHz and number, its range and bearing
 * from the player, its altitude, speed and heading - each rounded to its
 * RADAR_* step, so a track moving inside a step does not redraw the app -
 * and the picked track. Empty unless the RADAR tab is up and the MCS compat
 * (tacbft_compat_mcs) is loaded.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * The stepped picture <ARRAY>
 *
 * Example:
 * [] call tacbft_ew_fnc_radarKey
 *
 * Public: No
 */

if (GVAR(tab) isNotEqualTo TAB_RADAR || {isNil QEFUNC(compat_mcs,picture)}) exitWith {[]};

([] call EFUNC(compat_mcs,picture)) params ["", ["_masts", []], ["_tracks", []]];

[
    _masts apply {
        _x params ["_m", "_on", "_range", "_name"];
        [_name, _on, round _range, round ((player distance2D _m) / RADAR_STEP_M)]
    },
    _tracks apply {
        _x params ["_d", "_iff", "_jam", "", "_mhz", "_n"];
        [
            str _d, _iff, _jam, _mhz, _n,
            round ((player distance2D _d) / RADAR_STEP_M),
            round ((player getDir _d) / RADAR_BRG_STEP),
            round (((ASLToAGL getPosASL _d) select 2) / RADAR_ALT_STEP_M),
            round ((speed _d) / RADAR_SPEED_STEP),
            round ((getDir _d) / RADAR_BRG_STEP)
        ]
    },
    str GVAR(radarPick)
]
