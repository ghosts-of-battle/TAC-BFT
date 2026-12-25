#include "script_component.hpp"
/*
 * Author: YonV
 * Server, once the CBA settings are in: the admins from the setting Admins
 * (QGVAR(admins)), Steam ids with a comma or a space between (user, 2026-12-13:
 * "admin access needs to be set in cba with steam id's").
 *
 * Read once: a setting is a public variable, which a client could write, so a
 * later change counts from the next mission start.
 *
 * The PAC gives its own with FUNC(adminSource) under the source "pac". The
 * lists add up: a source adds people, it takes nobody off.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_common_fnc_adminsLoad
 *
 * Public: No
 */

if (!isServer) exitWith {};

private _fnc_ids = {
    params ["_text", "_name"];
    private _words = _text splitString ADMIN_ID_BREAKS;
    private _ids = _words select {_x regexMatch STEAM_ID_PATTERN};
    if (count _ids < count _words) then {
        WARNING_2("setting %1: not Steam ids, left out: %2",_name,_words - _ids);
    };
    _ids
};

[ADMINS_CBA, [GVAR(admins), "Admins"] call _fnc_ids] call FUNC(adminSource);

if (isClass (missionConfigFile >> "CfgTacbftAdmins")) then {
    WARNING("CfgTacbftAdmins in the mission is not read any more - use the CBA setting Admins");
};
