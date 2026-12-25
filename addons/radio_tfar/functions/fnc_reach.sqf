#include "script_component.hpp"
/*
 * Author: YonV
 * Each man's reach by TFAR, for the reach bars (tacbft_tacpad_fnc_reachBars).
 * TFAR's own rule, from its voice code (TeamSpeak plugin clientData.cpp
 * effectiveDistanceTo, the standalone's State.cpp effectiveDistance): the
 * path is distance + terrain x coefficient + terrain x coefficient x distance
 * / 2000, times the receiver's tf_receivingDistanceMultiplicator over
 * TFAR_globalRadioRangeCoef; it reaches when that is no more than the
 * sender's range (FUNC(reachRange)). Terrain is TFAR_fnc_calcTerrainInterception
 * (Public: No), from this player's eyes to his.
 *
 * Both ways must reach; the worse way sets the bars: 3 within a third of the
 * range, 2 within two thirds, 1 within it, REACH_OUT past it or with no radio
 * either side. Not counted: antennas, water, vehicle isolation, frequency.
 *
 * Arguments:
 * 0: The men <ARRAY>
 *
 * Return Value:
 * A level for each, in order <ARRAY>
 *
 * Example:
 * [[_unit]] call tacbft_radio_tfar_fnc_reach
 *
 * Public: No
 */

params [["_units", [], [[]]]];

private _me = missionNamespace getVariable ["TFAR_currentUnit", objNull];
if (isNull _me) exitWith {_units apply {REACH_KEEP}};

private _myRange = [_me] call FUNC(reachRange);
private _coef = missionNamespace getVariable ["TF_terrain_interception_coefficient", TERRAIN_COEF];
private _global = (missionNamespace getVariable ["TFAR_globalRadioRangeCoef", 1]) max GLOBAL_COEF_MIN;
private _myRecv = (_me getVariable [RECV_MULT_VAR, 1]) / _global;
private _myEyes = eyePos _me;

_units apply {
    private _unit = _x;
    private _theirRange = [_unit] call FUNC(reachRange);
    if ((!alive _unit) || (_myRange <= 0) || (_theirRange <= 0)) then {
        REACH_OUT
    } else {
        private _d = _myEyes distance (eyePos _unit);
        private _t = (_unit call TFAR_fnc_calcTerrainInterception) * _coef;
        private _path = _d + _t + _t * (_d / TERRAIN_SPAN);
        private _theirRecv = (_unit getVariable [RECV_MULT_VAR, 1]) / _global;
        private _share = ((_path * _theirRecv) / _myRange) max ((_path * _myRecv) / _theirRange);
        if (_share > 1) then {
            REACH_OUT
        } else {
            1 max (ceil ((1 - _share) * REACH_BARS)) min REACH_BARS
        };
    };
}
