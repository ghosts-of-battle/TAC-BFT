#include "script_component.hpp"
/*
 * Author: YonV
 * Server: one player's shots since his last line, written to the RPT while
 * the shot log is on.
 *
 * Arguments:
 * 0: Each [weapon, rounds] <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [[["arifle_MX_F", 12]]] remoteExecCall ["tacbft_app_adminpanel_fnc_srvShots", 2]
 *
 * Public: No
 */

params [["_list", [], [[]]]];

if (!isServer || {!GVAR(shotLog)}) exitWith {};
([] call EFUNC(common,sender)) params ["", "_unit"];
if (isNull _unit) exitWith {};
private _words = (_list select {_x isEqualTypeParams ["", 0]}) apply {
    format ["%1 x %2", _x # 1, getText (configFile >> "CfgWeapons" >> _x # 0 >> "displayName")]
};
INFO_2("shots: %1 fired %2",name _unit,_words joinString ", ");
