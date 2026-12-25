#include "script_component.hpp"
/*
 * Author: YonV
 * How risky it is to transmit on a net, as set by FUNC(setNetRisk): 0 clear
 * (the default for every net), 1 risky, 2 dangerous. A chip asks with its
 * net's id and its name, the first one set wins.
 *
 * Arguments:
 * 0: Net id or name <STRING>
 * 1: Another name it goes by, "" for none <STRING> (optional, default "")
 *
 * Return Value:
 * Level 0-2 <NUMBER>
 *
 * Example:
 * ["PLT"] call tacbft_devices_fnc_netRisk
 *
 * Public: Yes
 */

params [["_net", "", [""]], ["_also", "", [""]]];

private _risk = missionNamespace getVariable [QGVAR(netRisk), createHashMap];
if (count _risk isEqualTo 0) exitWith {NET_RISK_CLEAR};
private _level = _risk getOrDefault [toUpper _net, -1];
if (_level < 0 && _also isNotEqualTo "") then {_level = _risk getOrDefault [toUpper _also, -1]};
_level max NET_RISK_CLEAR
