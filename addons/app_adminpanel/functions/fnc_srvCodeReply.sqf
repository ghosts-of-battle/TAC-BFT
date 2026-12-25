#include "script_component.hpp"
/*
 * Author: YonV
 * Server: a REMOTE run's answer, passed to the admin who ran it - only from
 * the machine it was sent to.
 *
 * Arguments:
 * 0: The run's tag <STRING>
 * 1: The answer <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_tag, "212"] remoteExecCall ["tacbft_app_adminpanel_fnc_srvCodeReply", 2]
 *
 * Public: No
 */

params [["_tag", "", [""]], ["_text", "", [""]]];

if (!isServer) exitWith {};
private _pending = localNamespace getVariable [QGVAR(codePending), createHashMap];
private _run = _pending getOrDefault [_tag, []];
if (_run isEqualTo []) exitWith {};
_run params ["_admin", "_from", "_name"];
if (([] call EFUNC(common,sender)) # 0 isNotEqualTo _from) exitWith {};
_pending deleteAt _tag;
[_name, _text select [0, CODE_RESULT_MAX]] remoteExecCall [QFUNC(cltReturn), _admin];
