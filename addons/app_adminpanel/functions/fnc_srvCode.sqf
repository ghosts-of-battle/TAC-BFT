#include "script_component.hpp"
/*
 * Author: YonV
 * Server: the code box. Run here for SERVER; sent back to the admin's own
 * machine for LOCAL and to the man's for REMOTE (FUNC(cltCode)), the answer
 * coming back through here
 * (FUNC(srvCodeReply)). Only for the host, a #login admin or a listed admin
 * (tacbft_common_fnc_senderIsAdmin, strict): a Zeus or a TEMP ADMIN may use
 * the rest of the panel, not this.
 *
 * Arguments:
 * 0: The code <STRING>
 * 1: "server", "local" or "remote" <STRING>
 * 2: The man, for remote <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["count allUnits", "server", objNull] remoteExecCall ["tacbft_app_adminpanel_fnc_srvCode", 2]
 *
 * Public: No
 */

params [["_code", "", [""]], ["_where", "server", [""]], ["_man", objNull, [objNull]]];

if (!isServer || {!([] call EFUNC(common,senderIsAdmin))}) exitWith {};
([] call EFUNC(common,sender)) params ["_owner", "_admin"];
// Code runs as the server: #login, the host and the listed admins only, not a
// Zeus or a TEMP ADMIN grant (tacbft_common_fnc_adminCheck, strict).
if !([true] call EFUNC(common,senderIsAdmin)) exitWith {
    ["CODE needs #login, the host or the admin list.", true] remoteExecCall [QFUNC(cltNote), _owner];
};
INFO_2("code run by %1 (%2)",name _admin,_where);

// LOCAL: back to the admin's own machine; REMOTE: to the man's. Either way
// the answer comes back through here (FUNC(srvCodeReply)).
if (_where in ["local", "remote"]) exitWith {
    private _local = _where isEqualTo "local";
    if (!_local && {!isPlayer _man}) exitWith {};
    private _to = [owner _man, _owner] select _local;
    private _tag = format ["%1_%2", _owner, diag_tickTime];
    private _pending = localNamespace getVariable [QGVAR(codePending), createHashMap];
    _pending set [_tag, [_owner, _to, ["LOCAL", toUpper name _man] select !_local]];
    localNamespace setVariable [QGVAR(codePending), _pending];
    [_code, _tag] remoteExecCall [QFUNC(cltCode), _to];
};

private _result = [] call compile _code;
["SERVER", [_result] call FUNC(codeText)] remoteExecCall [QFUNC(cltReturn), _owner];
