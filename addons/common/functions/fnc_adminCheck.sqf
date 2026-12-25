#include "script_component.hpp"
/*
 * Author: YonV
 * Server: whether a connected machine is an admin, from the server's own
 * records only (review S1/S2, R2). Never a flag or list a client can write:
 * - the server's own machine (the host);
 * - logged in as the server's admin (#login);
 * - its player has a Zeus (user, 2026-12-20), not one the admin panel made;
 * - its Steam id on the server's admin list, kept in localNamespace, which
 *   is not networked (FUNC(adminSource): the mod's list, TAC//PAC's admins,
 *   grants made in this mission);
 * - the Everyone is an admin testing switch, as the server read it once
 *   when its settings loaded (XEH_postInit).
 *
 * Arguments:
 * 0: Owner (machine id) <NUMBER>
 * 1: Steam id <STRING>
 * 2: Strict: the host, #login and the listed admins only (not Zeus, not a
 *    TEMP ADMIN grant, not the testing switch) <BOOL> (optional, default false)
 *
 * Return Value:
 * Is an admin <BOOL>
 *
 * Example:
 * [owner _unit, getPlayerUID _unit] call tacbft_common_fnc_adminCheck
 *
 * Public: No
 */

params [["_owner", 0, [0]], ["_uid", "", [""]], ["_strict", false, [false]]];

if (!isServer) exitWith {false};
if (_owner isEqualTo SERVER_OWNER) exitWith {true};
if (_owner > 0 && {(admin _owner) isEqualTo ADMIN_LOGGED_IN}) exitWith {true};
// STRICT (the admin panel's code box): the host, #login and the listed admins
// only - no Zeus, no grant made in this mission, no testing switch.
if (_strict) exitWith {
    private _sources = localNamespace getVariable [QGVAR(adminSources), createHashMap];
    _uid isNotEqualTo "" && {(keys _sources) findIf {_x isNotEqualTo ADMIN_SOURCE_GRANTS && {_uid in (_sources get _x)}} >= 0}
};
if (localNamespace getVariable [QGVAR(everyoneAdmin), false]) exitWith {true};
// ZEUS (user, 2026-12-20: "zeus always has access to admin"): the player that
// machine owns has a Zeus assigned by the server. Not one the admin panel made
// (its ZEUS button): that one came from being an admin and does not keep him one,
// or a revoked TEMP ADMIN or a #logout would stay an admin through it.
if (_owner > 0 && {(allPlayers findIf {
    (owner _x) isEqualTo _owner
        && {!isNull getAssignedCuratorLogic _x}
        && {!((getAssignedCuratorLogic _x) getVariable [PANEL_ZEUS, false])}
}) >= 0}) exitWith {true};

_uid isNotEqualTo "" && {_uid in (localNamespace getVariable [QGVAR(adminUids), createHashMap])}
