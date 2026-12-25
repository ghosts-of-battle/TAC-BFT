#include "script_component.hpp"
/*
 * Author: YonV
 * Server: an admin makes a player an admin or a BFT admin in the ADMIN app, or
 * takes it back. Kept in the server's profile. Only a server admin may: a BFT
 * admin changes the set-up, not who changes it.
 *
 * Only what was given in the app can be taken back here; the mission's and the
 * PAC's lists are their own.
 *
 * Arguments:
 * 0: Steam id <STRING>
 * 1: Level - 0 none, 1 BFT admin, 2 admin <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_uid, 1] remoteExecCall ["tacbft_common_fnc_srvAdmin", 2]
 *
 * Public: No
 */

params [["_uid", "", [""]], ["_level", 0, [0]]];

if (!isServer || _uid isEqualTo "") exitWith {};
if !([] call FUNC(senderIsAdmin)) exitWith {
    WARNING_1("srvAdmin: refused - machine %1 is not an admin",remoteExecutedOwner);
};

GVAR(appAdmins) params ["_admins", "_bftAdmins"];
_admins = _admins - [_uid];
_bftAdmins = _bftAdmins - [_uid];
switch (_level) do {
    case ADMIN_LEVEL_FULL: {_admins pushBack _uid};
    case ADMIN_LEVEL_BFT: {_bftAdmins pushBack _uid};
};

GVAR(appAdmins) = [_admins, _bftAdmins];
publicVariable QGVAR(appAdmins);
profileNamespace setVariable [QGVAR(appAdmins), GVAR(appAdmins)];
saveProfileNamespace;
[ADMINS_APP, _admins] call FUNC(adminSource);
[ADMINS_APP, _bftAdmins] call FUNC(setupSource);
INFO_3("admin list: %1 set to level %2 by machine %3",_uid,_level,remoteExecutedOwner);
