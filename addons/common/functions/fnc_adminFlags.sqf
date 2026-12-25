#include "script_component.hpp"
/*
 * Author: YonV
 * Server: sets every player's public admin flag (QGVAR(isAdmin)) from the
 * server's own decision (FUNC(adminCheck)). The flag is for screens and
 * client-side gates only - who sees the console, the (ADMIN) chat tag. A client
 * can still set it on himself; no server check ever reads it (review S1).
 * A player who is no longer an admin loses the Zeus the admin panel made him.
 *
 * Arguments:
 * 0: Only this unit <OBJECT> (default: every player)
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_common_fnc_adminFlags
 *
 * Public: No
 */

params [["_only", objNull, [objNull]]];

if (!isServer) exitWith {};

private _units = [[_only], allPlayers] select (isNull _only);
{
    private _is = [owner _x, getPlayerUID _x] call FUNC(adminCheck);
    if ((_x getVariable [QGVAR(isAdmin), false]) isNotEqualTo _is) then {
        _x setVariable [QGVAR(isAdmin), _is, true];
    };
    // A Zeus the admin panel made goes with the admin: a revoked TEMP ADMIN
    // at once (FUNC(adminSource) runs this), a #logout at the next pass.
    private _logic = getAssignedCuratorLogic _x;
    if (!_is && {!isNull _logic} && {_logic getVariable [PANEL_ZEUS, false]}) then {
        unassignCurator _logic;
        deleteVehicle _logic;
        INFO_1("admin: took the panel's Zeus from %1, no longer an admin",name _x);
    };
} forEach (_units select {!isNull _x});
