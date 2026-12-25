#include "script_component.hpp"
/*
 * Author: YonV
 * Writes the items to the server's profile under the mission's key
 * (FUNC(missionKey)), and to the database when the server has one (tacbft_db,
 * 2026-12-15), when something changed since the last write - every
 * SAVE_EVERY seconds from the server's tick, and at the mission's end.
 *
 * Arguments:
 * 0: Write even when nothing changed <BOOL> (optional, default false)
 *
 * Return Value:
 * Written <BOOL>
 *
 * Example:
 * [true] call tacbft_draw_fnc_srvSave
 *
 * Public: No
 */

params [["_force", false, [false]]];

if (!isServer || {!GVAR(loaded)}) exitWith {false};
if (!GVAR(dirty) && !_force) exitWith {false};
GVAR(dirty) = false;
private _rows = (values GVAR(store)) apply {
    private _copy = +_x;
    _copy set ["side", [_x get "side"] call EFUNC(common,sideToText)];
    _copy toArray false
};
private _key = [STORE_KEY] call FUNC(missionKey);
profileNamespace setVariable [_key, [GVAR(serial), _rows]];
saveProfileNamespace;
if (!isNil QEFUNC(db,on) && {[] call OPTFUNC(db,on)}) then {
    [format [DB_KEY, _key], str [GVAR(serial), _rows]] call OPTFUNC(db,put);
};
true
