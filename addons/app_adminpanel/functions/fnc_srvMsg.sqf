#include "script_component.hpp"
/*
 * Author: YonV
 * Server: one message. Anyone may write to the admins; an admin may also write
 * to everyone or to one player. The sender's name is the server's, never the
 * message's. The sender gets his own copy.
 *
 * Arguments:
 * 0: To - "all", "admins" or a Steam id <STRING>
 * 1: The words <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["admins", "Stuck at 038 121"] remoteExecCall ["tacbft_app_adminpanel_fnc_srvMsg", 2]
 *
 * Public: No
 */

params [["_to", MSG_TO_ADMINS, [""]], ["_text", "", [""]]];

if (!isServer) exitWith {};
_text = (trim _text) select [0, MSG_MAX_CHARS];
if (_text isEqualTo "") exitWith {};
([] call EFUNC(common,sender)) params ["_owner", "_unit"];
if (isNull _unit) exitWith {};
if !([] call EFUNC(common,senderIsAdmin)) then {_to = MSG_TO_ADMINS};

private _players = allPlayers - entities "HeadlessClient_F";
private _label = "ADMINS";
private _reach = switch (_to) do {
    case MSG_TO_ALL: {_label = "ALL"; _players};
    case MSG_TO_ADMINS: {_players select {[owner _x, getPlayerUID _x] call EFUNC(common,adminCheck)}};
    default {
        private _one = _players select {(getPlayerUID _x) isEqualTo _to};
        _label = toUpper name (_one param [0, objNull]);
        _one
    };
};
private _from = name _unit;
{
    if ((owner _x) isNotEqualTo _owner) then {[_from, _label, _text, false] remoteExecCall [QFUNC(cltMsg), owner _x]};
} forEach _reach;
[_from, _label, _text, true] remoteExecCall [QFUNC(cltMsg), _owner];
INFO_3("message from %1 to %2: %3",_from,_label,_text);
