#include "script_component.hpp"
/*
 * Author: YonV
 * Writes the mission's C2 to the database (tacbft_db, user 2026-12-15: live
 * mission state): the measures drawn in game - an order's come from the order
 * again - and each side's board (columns, statuses, overrides, orders, the
 * last report). Only when it changed since the last write; every STATE_EVERY
 * seconds and at the mission's end. Not before the saved state is in
 * (FUNC(srvStateLoad)). Server, with a database only.
 *
 * Arguments:
 * 0: Write even when nothing changed <BOOL> (optional, default false)
 *
 * Return Value:
 * Sent <BOOL>
 *
 * Example:
 * [true] call tacbft_c2_fnc_srvStateSave
 *
 * Public: No
 */

params [["_force", false, [false]]];

if (!isServer || {!GVAR(stateLoaded)} || {isNil QEFUNC(db,on)} || {!([] call OPTFUNC(db,on))}) exitWith {false};

private _ids = keys GVAR(measures);
_ids sort true;
private _measures = [];
{
    private _measure = GVAR(measures) get _x;
    if ((_measure getOrDefault ["source", ""]) isEqualTo SOURCE_ORDER) then {continue};
    private _copy = +_measure;
    _copy set ["side", [_measure getOrDefault ["side", sideUnknown]] call EFUNC(common,sideToText)];
    _measures pushBack (_copy toArray false);
} forEach _ids;

private _sides = keys GVAR(boards);
_sides sort true;
private _boards = _sides apply {
    private _board = GVAR(boards) get _x;
    [_x, [
        ["columns", _board get "columns"],
        ["status", (_board get "status") toArray false],
        ["tracks", (_board get "tracks") toArray false],
        ["override", (_board get "override") toArray false],
        ["orders", (_board get "orders") toArray false],
        ["last", _board get "last"]
    ]]
};

private _text = str [GVAR(serial), _measures, _boards];
if (_text isEqualTo GVAR(stateSent) && !_force) exitWith {false};
GVAR(stateSent) = _text;
[format [STATE_DB_KEY, STATE_MISSION_KEY], _text] call OPTFUNC(db,put)
