#include "script_component.hpp"
/*
 * Author: YonV
 * Runs the code box: here (LOCAL), on the server (SERVER), or on the picked
 * man's machine (REMOTE). All three go to the server, which checks the
 * sender may use the code box before it runs or sends anything back
 * (FUNC(srvCode)).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_app_adminpanel_fnc_codeRun
 *
 * Public: No
 */

private _code = trim GVAR(code);
if (_code isEqualTo "") exitWith {};

if ((GVAR(history) param [count GVAR(history) - 1, ""]) isNotEqualTo _code) then {GVAR(history) pushBack _code};
if (count GVAR(history) > CODE_HISTORY_MAX) then {GVAR(history) deleteAt 0};
GVAR(historyAt) = -1;

switch (GVAR(codeTarget)) do {
    // LOCAL asks the server too: it is sent back here to run only for the
    // host, #login or a listed admin (FUNC(srvCode)). Run here unasked, a Zeus
    // or a TEMP ADMIN could remoteExec code to the server from it.
    case "local": {[_code, "local", objNull] remoteExecCall [QFUNC(srvCode), SERVER_ID]};
    case "remote": {
        private _man = [GVAR(target)] call FUNC(man);
        if (!isPlayer _man) exitWith {[NOTE_TITLE, "Pick a player first.", RGBA_BAD] call EFUNC(notify,notify)};
        [_code, "remote", _man] remoteExecCall [QFUNC(srvCode), SERVER_ID];
    };
    default {[_code, "server", objNull] remoteExecCall [QFUNC(srvCode), SERVER_ID]};
};
