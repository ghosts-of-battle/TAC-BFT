#include "script_component.hpp"
/*
 * Author: YonV
 * Server: MCS's jammers as EW emitters. Every workstation MCS lists in
 * mcs_netPublic as emitting (field 5, its transmitter really on the air
 * through a mast head) is registered with tacbft_ew_fnc_addEmitter on its
 * container, on the drone video band, for the side of its network - so our ES
 * hears it, DFs it and classes it JAM like any jammer, and an enemy's MCS
 * container is found the way an enemy jammer site is. A workstation that stops
 * emitting, or whose container is gone, is removed again.
 *
 * Without the EW addon this does nothing.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_compat_mcs_fnc_emitters
 *
 * Public: No
 */

if (!isServer || {isNil QEFUNC(ew,addEmitter)}) exitWith {};

private _live = [];
{
    if !(_x select NET_I_EMIT) then {continue};
    private _c = _x select NET_I_CONTAINER;
    if (isNull _c || {!alive _c}) then {continue};

    private _id = format [EMITTER_ID, netId _c, _x select NET_I_WS];
    _live pushBack _id;
    if (_id in GVAR(emitters)) then {continue};

    private _side = [_x select NET_I_NET] call EFUNC(common,sideFromText);
    private _got = [_c, EMITTER_BANDS, EMITTER_DBM, EMITTER_INTENT, _side, _id] call EFUNC(ew,addEmitter);
    if (_got isNotEqualTo "") then {
        GVAR(emitters) set [_id, _c];
        TRACE_2("MCS jammer on air",_id,_x select NET_I_CALLSIGN);
    };
} forEach (missionNamespace getVariable ["mcs_netPublic", []]);

{
    if (_x in _live) then {continue};
    [_x] call EFUNC(ew,removeEmitter);
    GVAR(emitters) deleteAt _x;
} forEach (keys GVAR(emitters));
