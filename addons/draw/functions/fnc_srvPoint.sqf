#include "script_component.hpp"
/*
 * Author: YonV
 * POINT HERE on the server (user, 2026-12-24: press on the map to show your
 * squad a short-lived pointer): the sender's squad - every man of his group -
 * gets the pointer (FUNC(pointShow)). One every POINT_GAP_S a man; a press
 * sooner is dropped.
 *
 * Arguments:
 * 0: Sender <OBJECT>
 * 1: Where, world position <ARRAY>
 *
 * Return Value:
 * Sent <BOOL>
 *
 * Example:
 * [player, _pos] remoteExecCall ["tacbft_draw_fnc_srvPoint", 2]
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]], ["_pos", [], [[]], [2, 3]]];

if (!isServer || {!([_unit] call EFUNC(common,senderIs))} || {isNull _unit} || {!alive _unit}) exitWith {false};
if !((_pos select 0) isEqualType 0 && {(_pos select 1) isEqualType 0}) exitWith {false};

private _last = _unit getVariable [QGVAR(pointLast), -POINT_GAP_S];
if (time - _last < POINT_GAP_S) exitWith {false};
_unit setVariable [QGVAR(pointLast), time];

private _to = (units group _unit) select {isPlayer _x};
if (_to isEqualTo []) exitWith {false};
[[_pos select 0, _pos select 1], name _unit] remoteExecCall [QFUNC(pointShow), _to];
true
