#include "script_component.hpp"
/*
 * Author: YonV
 * Sends what this player fired since the last time, in one line, to the
 * server's RPT (FUNC(srvShots)).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_app_adminpanel_fnc_shotsSend
 *
 * Public: No
 */

if (count GVAR(shots) isEqualTo 0) exitWith {};
private _list = GVAR(shots) toArray false;
GVAR(shots) = createHashMap;
[_list] remoteExecCall [QFUNC(srvShots), SERVER_ID];
