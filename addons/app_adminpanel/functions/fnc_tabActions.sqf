#include "script_component.hpp"
/*
 * Author: YonV
 * ACTIONS, in this order: MOVE (go to him, bring him, unstuck 2 m north,
 * south, east or west), WATCH AND TALK (spectate, message),
 * TOOLS (god mode, infinite ammo, invisible, arsenal), ADMIN (temp admin,
 * kick, ban).
 *
 * Arguments:
 * 0: The tab's body <CONTROL>
 * 1: Width <NUMBER>
 * 2: Row height <NUMBER>
 * 3: The man <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_body, _w, _rowH, _man] call tacbft_app_adminpanel_fnc_tabActions
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_w", 0, [0]], ["_rowH", 0, [0]], ["_man", objNull, [objNull]]];

if (isNull _man) exitWith {
    [_body, [0, 0, _w, _rowH], "NO ONE IN IT.", ["dim"] call EFUNC(tacpad,theme), TEXT_BODY] call EFUNC(tacpad,drawText);
};

private _top = 0;
private _pad = PAD * HOST_W;

_top = [_body, _top, _w, _rowH, "MOVE"] call FUNC(heading);
_top = [_body, _top, _w, _rowH, [
    ["GO TO", {params ["_man"]; ["send", player, [getPosATL _man, _man]] call FUNC(act)}, [_man]],
    ["BRING", {params ["_man"]; ["send", _man, [getPosATL player, player]] call FUNC(act)}, [_man]]
]] call FUNC(buttons);

// UNSTUCK 2 M (user, 2026-12-20): one press moves him two metres that way.
private _labelW = _w * 0.3;
[_body, [0, _top, _labelW, _rowH], format ["UNSTUCK %1 M", NUDGE_M], ["dim"] call EFUNC(tacpad,theme), TEXT_LABEL, true] call EFUNC(tacpad,drawText);
private _ways = NUDGE_WAYS;
private _bw = (_w - _labelW - _pad * count _ways) / count _ways;
{
    _x params ["_word", "_east", "_north"];
    [_body, [_labelW + _pad + _forEachIndex * (_bw + _pad), _top, _bw, _rowH], _word, {
        params ["_man", "_east", "_north"];
        ["nudge", _man, [_east, _north]] call FUNC(act);
    }, [_man, _east, _north]] call FUNC(button);
} forEach _ways;
_top = _top + _rowH + PAD * HOST_H;

_top = [_body, _top, _w, _rowH, "WATCH AND TALK"] call FUNC(heading);
_top = [_body, _top, _w, _rowH, [
    ["SPECTATE", {[] call FUNC(spectate)}],
    ["MESSAGE", {
        params ["_man"];
        GVAR(msgTo) = getPlayerUID _man;
        uiNamespace setVariable [QGVAR(page), "messages"];
        [] call FUNC(redraw);
    }, [_man]]
]] call FUNC(buttons);

_top = [_body, _top, _w, _rowH, "TOOLS"] call FUNC(heading);
_top = [_body, _top, _w, _rowH, [
    ["GOD MODE", {params ["_man"]; ["god", _man] call FUNC(act)}, [_man], _man getVariable [QGVAR(god), false]],
    ["INF AMMO", {params ["_man"]; ["ammo", _man] call FUNC(act)}, [_man], _man getVariable [QGVAR(ammo), false]]
]] call FUNC(buttons);
_top = [_body, _top, _w, _rowH, [
    ["INVISIBLE", {params ["_man"]; ["invisible", _man] call FUNC(act)}, [_man], _man getVariable [QGVAR(invisible), false]],
    ["ARSENAL", {params ["_man"]; ["arsenal", _man] call FUNC(act)}, [_man]]
]] call FUNC(buttons);

// Admin and the two removals last, together (user, 2026-12-20: weird order).
_top = [_body, _top, _w, _rowH, "ADMIN"] call FUNC(heading);
private _temp = (getPlayerUID _man) in (GVAR(stats) param [4, []]);
[_body, _top, _w, _rowH, [
    ["TEMP ADMIN", {params ["_man"]; ["tempAdmin", _man] call FUNC(act)}, [_man], _temp],
    [["KICK", "PRESS AGAIN"] select (["kick", true] call FUNC(armed)), {params ["_man"]; ["kick", _man] call FUNC(serverCommand)}, [_man]],
    [["BAN", "PRESS AGAIN"] select (["ban", true] call FUNC(armed)), {params ["_man"]; ["ban", _man] call FUNC(serverCommand)}, [_man]]
]] call FUNC(buttons);
