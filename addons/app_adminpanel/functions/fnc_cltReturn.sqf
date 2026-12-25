#include "script_component.hpp"
/*
 * Author: YonV
 * One answer for the code box: kept, newest first, and the panel redrawn.
 * Only taken from this machine or the server.
 *
 * Arguments:
 * 0: Where it ran <STRING>
 * 1: The answer <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["SERVER", "212"] remoteExecCall ["tacbft_app_adminpanel_fnc_cltReturn", _owner]
 *
 * Public: No
 */

params [["_where", "", [""]], ["_text", "", [""]]];

if !([] call EFUNC(common,fromServer)) exitWith {};
private _at = [dayTime, "HH:MM:SS"] call BIS_fnc_timeToString;
GVAR(log) insert [0, [[_at, _where, _text]]];
if (count GVAR(log) > CODE_LOG_MAX) then {GVAR(log) resize CODE_LOG_MAX};
[] call FUNC(redraw);
