#include "script_component.hpp"
/*
 * Author: YonV
 * What the DRONES board says, as one string. The board redraws only when this
 * changes; continuous values are stepped (quality and battery to tenths, the
 * picked drone's height, speed, heading and distance on MAP, a track's range
 * and bearing on AIR PICTURE) so a moving drone does not rebuild the buttons
 * under a press every two seconds. The feed's HUD and the map layer are not
 * in it - they keep themselves current.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Key <STRING>
 *
 * Example:
 * private _key = [] call tacbft_tacpad_apps_fnc_appDronesKey
 *
 * Public: No
 */

private _tab = uiNamespace getVariable [QGVAR(dronesTab), DRONES_TAB_MAP];
private _pick = uiNamespace getVariable [QGVAR(dronesPick), objNull];

private _rows = ([] call FUNC(appDronesData)) apply {
    _x params ["_uav", "_name", "_word", "_q", "_batt", "_task", "_mine", "_op", "_can", "", "_why", "_lasing", "_laser", "_mode", "_mcs", "_mhz"];
    [netId _uav, _word, round (_q * DRONES_KEY_STEPS), round (_batt * DRONES_KEY_STEPS), _task, _mine, _op, _can, _why, _lasing, _laser, _mode, _mcs, round _mhz]
};

// The live stats the MAP column prints: every drone's row line, the picked
// drone's card.
private _ids = _rows apply {_x select 0};
private _live = if (_tab isEqualTo DRONES_TAB_MAP) then {
    (allUnitsUAV select {alive _x && {(netId _x) in _ids}}) apply {
        [
            netId _x,
            round (((getPos _x) select 2) / DRONES_KEY_ALT_M),
            round (speed _x / DRONES_KEY_KMH),
            round ((player distance2D _x) / DRONES_KEY_DIST_M),
            [0, round (getDir _x / DRONES_KEY_BRG_DEG)] select (_x isEqualTo _pick)
        ]
    }
} else {[]};

private _enemy = if (isNil QEFUNC(hacking,scannerRead) || {!([player] call EFUNC(hacking,hasScanner))}) then {[]} else {
    private _read = [] call EFUNC(hacking,scannerRead);
    [_read param [0, 0], round ((_read param [1, -1]) / DRONES_KEY_RANGE_M), round ((_read param [2, -1]) / DRONES_KEY_BRG_DEG), _read param [7, ""]]
};

// The MCS air picture, stepped, on AIR PICTURE only.
private _air = if (_tab isEqualTo DRONES_TAB_AIR && {!isNil QEFUNC(compat_mcs,picture)}) then {
    ([] call EFUNC(compat_mcs,picture)) params ["", "_masts", "_tracks"];
    [
        _masts apply {[netId (_x select 0), _x select 1]},
        _tracks apply {
            _x params ["_d", "_iff", "_jam", "", "_mhz", "_number"];
            [_number, _iff, _jam, round _mhz, round ((player distance2D _d) / DRONES_KEY_RANGE_M), round ((player getDir _d) / DRONES_KEY_BRG_DEG)]
        }
    ]
} else {[]};

str [
    _rows,
    _live,
    _enemy,
    _air,
    _tab,
    netId _pick,
    uiNamespace getVariable [QGVAR(dronesMapMode), ""],
    uiNamespace getVariable [QGVAR(dronesAirPick), ""]
]
