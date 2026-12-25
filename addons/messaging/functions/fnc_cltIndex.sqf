#include "script_component.hpp"
/*
 * Author: YonV
 * Receives this player's whole index from the server and replaces the local one.
 * A replace rather than a merge: the server's answer is the truth, and a merge
 * would keep rows for threads the player has since lost access to. A thread
 * this client has cached takes the row's status (CLOSED among them).
 *
 * Sent by remoteExecCall from the server (FUNC(srvIndexPush)), and taken only
 * from the server (review S7): a CBA event any client could raise would let
 * it overwrite another player's index.
 *
 * Arguments:
 * 0: Index entries <ARRAY> - each the array form of an index HashMap
 *
 * Return Value:
 * None
 *
 * Example:
 * [_rows] remoteExecCall ["tacbft_messaging_fnc_cltIndex", _unit]
 *
 * Public: No
 */

params [["_entries", [], [[]]]];

if !([] call EFUNC(common,fromServer)) exitWith {};

GVAR(index) = _entries apply {createHashMapFromArray _x};

// THE CACHED HEADERS MOVE WITH THE INDEX, as with a delivery (FUNC(cltReceive)):
// a thread the server closed for being idle (FUNC(srvSweep)) sends no message,
// only this, and the reply buttons read the cached copy.
private _cache = missionNamespace getVariable [QGVAR(cache), createHashMap];
{
    private _cached = _cache getOrDefault [_x getOrDefault ["threadId", ""], []];
    if (_cached isEqualTo []) then {continue};
    private _entry = _x;
    private _thread = _cached # 0;
    {
        _thread set [_x, _entry getOrDefault [_x, _thread getOrDefault [_x, ""]]];
    } forEach ["status", "priority", "claimedBy", "lastActivity", "subject"];
    _thread set ["closed", (_entry getOrDefault ["status", ""]) in ["CLOSED", "ABORTED"]];
} forEach GVAR(index);

[QGVAR(indexRefreshed), []] call CBA_fnc_localEvent;
