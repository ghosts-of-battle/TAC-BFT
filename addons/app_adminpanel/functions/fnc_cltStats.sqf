#include "script_component.hpp"
/*
 * Author: YonV
 * The server's readings for the top bar: FPS, AI, players, locked, this
 * mission's admin grants and the shot log. Only taken from the server.
 *
 * Arguments:
 * 0: The readings <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_stats] remoteExecCall ["tacbft_app_adminpanel_fnc_cltStats", _owner]
 *
 * Public: No
 */

params [["_stats", [], [[]]]];

if (!([] call EFUNC(common,fromServer)) || {count _stats < 6}) exitWith {};
GVAR(stats) = _stats;
