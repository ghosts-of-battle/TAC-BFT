#include "script_component.hpp"
/*
 * Author: YonV
 * Takes a TIC mark (FUNC(srvTic)) off the maps of its side, asked by anyone
 * on that side (FUNC(ticRadialItems)).
 *
 * Arguments:
 * 0: Asking player <OBJECT>
 * 1: Marker name <STRING>
 *
 * Return Value:
 * Taken off <BOOL>
 *
 * Example:
 * [player, _name] remoteExecCall ["tacbft_messaging_fnc_srvTicClear", 2]
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]], ["_name", "", [""]]];

if (!isServer || {isNull _unit} || {!([_unit] call EFUNC(common,senderIs))}) exitWith {false};
private _side = GVAR(ticSides) getOrDefault [_name, sideUnknown];
if (_side isNotEqualTo side group _unit) exitWith {false};
GVAR(ticSides) deleteAt _name;
[_name, []] remoteExecCall [QFUNC(cltMarker), allPlayers select {side group _x isEqualTo _side}];
true
