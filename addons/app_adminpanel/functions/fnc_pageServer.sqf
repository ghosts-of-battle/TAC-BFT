#include "script_component.hpp"
/*
 * Author: YonV
 * SERVER: ZEUS and SPECTATOR for you, HEAL ALL, LOCK or UNLOCK, the server's
 * readings, and who is an admin (TEMP for this mission's grants).
 *
 * Arguments:
 * 0: The page's body <CONTROL>
 * 1: Width <NUMBER>
 * 2: Row height <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_body, _w, _rowH] call tacbft_app_adminpanel_fnc_pageServer
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_w", 0, [0]], ["_rowH", 0, [0]]];

GVAR(stats) params ["_fps", "_ai", "_players", "_locked", "_grants"];
private _top = [_body, 0, _w, _rowH, [
    ["ZEUS", {["zeus", player] call FUNC(act)}, [], !isNull getAssignedCuratorLogic player],
    ["SPECTATOR", {[] call FUNC(spectate)}]
]] call FUNC(buttons);
_top = [_body, _top, _w, _rowH, [
    ["HEAL ALL", {["healAll"] call FUNC(act)}],
    [["LOCK", "UNLOCK"] select _locked, {["lock", objNull] call FUNC(serverCommand)}, [], _locked]
]] call FUNC(buttons);
_top = _top + PAD * HOST_H;
_top = [_body, _top, _w, _rowH, "SERVER FPS", str _fps] call FUNC(row);
_top = [_body, _top, _w, _rowH, "AI", str _ai] call FUNC(row);
_top = [_body, _top, _w, _rowH, "PLAYERS", str _players] call FUNC(row);
_top = _top + PAD * HOST_H;
_top = [_body, _top, _w, _rowH, "ADMINS"] call FUNC(heading);
{
    private _temp = (getPlayerUID _x) in _grants;
    _top = [_body, _top, _w, _rowH, toUpper name _x, ["", "TEMP"] select _temp] call FUNC(row);
} forEach (allPlayers select {_x getVariable [QEGVAR(common,isAdmin), false]});
