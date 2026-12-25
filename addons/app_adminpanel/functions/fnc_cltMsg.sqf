#include "script_component.hpp"
/*
 * Author: YonV
 * A message through the server: kept, newest first, shown as a notification
 * when it is not your own, and counted on the top bar's MESSAGES. Only taken
 * from the server.
 *
 * Arguments:
 * 0: From <STRING>
 * 1: To <STRING>
 * 2: The words <STRING>
 * 3: It is your own <BOOL>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["HALE", "ADMINS", "Stuck at 038 121", false] remoteExecCall ["tacbft_app_adminpanel_fnc_cltMsg", _owner]
 *
 * Public: No
 */

params [["_from", "", [""]], ["_to", "", [""]], ["_text", "", [""]], ["_own", false, [false]]];

if !([] call EFUNC(common,fromServer)) exitWith {};
private _at = [dayTime, "HH:MM"] call BIS_fnc_timeToString;
GVAR(messages) insert [0, [[_at, _from, _to, _text]]];
if (count GVAR(messages) > MSG_KEPT) then {GVAR(messages) resize MSG_KEPT};
if (!_own) then {
    GVAR(unread) = GVAR(unread) + 1;
    [format ["MESSAGE FROM %1", toUpper _from], _text, RGBA_GOOD] call EFUNC(notify,notify);
};
[] call FUNC(msgRedraw);
