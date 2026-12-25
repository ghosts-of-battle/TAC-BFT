#include "script_component.hpp"
/*
 * Author: YonV
 * On the man's machine (REMOTE) or the admin's own (LOCAL), on the server's
 * word (FUNC(srvCode)): runs the admin's code and sends
 * the answer back through the server. Only taken from the server.
 *
 * Arguments:
 * 0: The code <STRING>
 * 1: The run's tag <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_code, _tag] remoteExecCall ["tacbft_app_adminpanel_fnc_cltCode", _man]
 *
 * Public: No
 */

params [["_code", "", [""]], ["_tag", "", [""]]];

if !([] call EFUNC(common,fromServer)) exitWith {};
private _result = [] call compile _code;
[_tag, [_result] call FUNC(codeText)] remoteExecCall [QFUNC(srvCodeReply), SERVER_ID];
