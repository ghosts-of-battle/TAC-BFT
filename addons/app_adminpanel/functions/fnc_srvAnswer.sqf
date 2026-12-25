#include "script_component.hpp"
/*
 * Author: YonV
 * Server: passes an answer from the machine an action ran on (FUNC(cltLocal):
 * "Healed", "Woke", "Rearmed") to the admin who asked. The admin's screen
 * takes notes from the server only (FUNC(cltNote)), so the answer comes back
 * through here, as the code box's does (FUNC(srvCodeReply)). Only from a
 * machine FUNC(srvAct) sent that admin's action to, not long ago; one answer
 * each.
 *
 * Arguments:
 * 0: The admin's machine <NUMBER>
 * 1: The answer <STRING>
 * 2: Bad news <BOOL> (optional, default false)
 *
 * Return Value:
 * None
 *
 * Example:
 * [_admin, "Healed SMITH."] remoteExecCall ["tacbft_app_adminpanel_fnc_srvAnswer", 2]
 *
 * Public: No
 */

params [["_admin", 0, [0]], ["_text", "", [""]], ["_bad", false, [false]]];

if (!isServer || _text isEqualTo "") exitWith {};
private _key = format ["%1:%2", ([] call EFUNC(common,sender)) # 0, _admin];
private _until = GVAR(answers) getOrDefault [_key, -1];
if (_until < diag_tickTime) exitWith {};
GVAR(answers) deleteAt _key;
[_text select [0, ANSWER_MAX], _bad] remoteExecCall [QFUNC(cltNote), _admin];
