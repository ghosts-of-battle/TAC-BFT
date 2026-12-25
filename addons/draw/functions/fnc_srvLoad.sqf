#include "script_component.hpp"
/*
 * Author: YonV
 * Loads this mission's items (FUNC(srvSave)) and publishes them, side by
 * side: from the database when the server has one (tacbft_db, 2026-12-15),
 * else, or when it has none for this mission or does not answer, from the
 * server's profile. Nothing is written before they are in (FUNC(srvLoadRows)).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_draw_fnc_srvLoad
 *
 * Public: No
 */

if (!isServer) exitWith {};
private _key = [STORE_KEY] call FUNC(missionKey);
private _profile = profileNamespace getVariable [_key, [0, []]];
private _asked = !isNil QEFUNC(db,get) && {[format [DB_KEY, _key], {
    params ["_profile", "_text", "_state"];
    private _saved = if (_state isEqualTo DB_OK) then {parseSimpleArray _text} else {[]};
    if (_saved isEqualType [] && {count _saved isEqualTo 2}) then {
        [_saved, "the database"] call FUNC(srvLoadRows);
    } else {
        [_profile, "the server's profile"] call FUNC(srvLoadRows);
    };
}, _profile] call OPTFUNC(db,get)};
if (!_asked) then {
    [_profile, "the server's profile"] call FUNC(srvLoadRows);
};
