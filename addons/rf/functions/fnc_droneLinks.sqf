#include "script_component.hpp"
/*
 * Author: YonV
 * Server, every DRONE_TICK_S: every drone's video link is an RF node (user,
 * 2026-11-27). A live UAV (allUnitsUAV) that carries no node yet - Drone40's
 * relays and decoys register their own, and a decoy must stay a radio - is
 * registered with the "drone" profile (VIDEO band, no nets: it is heard, it
 * meshes with nothing), its side, no holder and the data intent "video". It is
 * on the air - "on" and "tx" - while its engine runs or a terminal is linked
 * to it, so a parked drone sends nothing. A dead drone's node is dropped; one
 * whose object is deleted RF's tick drops by itself.
 *
 * What it gives: EW hears every drone link on the air as a VIDEO track (ES,
 * DF, the DRONE LINK HEARD warning, targeted jamming on its MHz), and with
 * Military Container Systems loaded that MHz is the drone's MCS frequency too
 * (tacbft_compat_mcs_fnc_freqSync).
 *
 * Arguments:
 * 0: PFH arguments (unused) <ARRAY>
 * 1: PFH handle <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [LINKFUNC(droneLinks), DRONE_TICK_S, []] call CBA_fnc_addPerFrameHandler
 *
 * Public: No
 */

if (!isServer) exitWith {};

// Drones another mod has a node on, by object.
private _taken = [];
{
    if ((_y getOrDefault ["owner", ""]) isNotEqualTo DRONE_OWNER) then {
        _taken pushBack (_y getOrDefault ["object", objNull]);
    };
} forEach GVAR(nodes);

{
    private _uav = _y;
    if (!alive _uav || {_uav in _taken}) then {
        [_x] call FUNC(unregister);
        GVAR(droneNodes) deleteAt _x;
    };
} forEach (+GVAR(droneNodes));

{
    private _id = format [DRONE_ID, netId _x];
    if !(_id in GVAR(droneNodes)) then {
        if (_x in _taken) then {continue};
        private _got = [_x, DRONE_PROFILE, [], _id, DRONE_OWNER, objNull, side group _x, DRONE_DATA] call FUNC(register);
        if (_got isEqualTo "") then {continue};
        GVAR(droneNodes) set [_id, _x];
        // A new node starts on and silent; its first state is always sent.
        _x setVariable [QGVAR(droneOnAir), nil];
        TRACE_2("drone link registered",_id,typeOf _x);
    };

    private _air = isEngineOn _x || {isUAVConnected _x};
    if (_air isEqualTo (_x getVariable [QGVAR(droneOnAir), -1])) then {continue};
    _x setVariable [QGVAR(droneOnAir), _air];
    [_id, [["on", _air], ["tx", _air]]] call FUNC(setState);
} forEach (allUnitsUAV select {alive _x});
