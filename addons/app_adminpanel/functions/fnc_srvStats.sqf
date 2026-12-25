#include "script_component.hpp"
/*
 * Author: YonV
 * Server, every few seconds: its FPS, the AI and the players, whether it is
 * locked, this mission's admin grants and the shot log, to every admin.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_app_adminpanel_fnc_srvStats
 *
 * Public: No
 */

private _admins = allPlayers select {_x getVariable [QEGVAR(common,isAdmin), false]};
if (_admins isEqualTo []) exitWith {};
private _players = count (allPlayers - entities "HeadlessClient_F");
private _stats = [round diag_fps, {!isPlayer _x} count allUnits, _players, GVAR(locked), +GVAR(grants), GVAR(shotLog)];
{[_stats] remoteExecCall [QFUNC(cltStats), owner _x]} forEach _admins;
