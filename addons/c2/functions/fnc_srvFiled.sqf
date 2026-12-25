#include "script_component.hpp"
/*
 * Author: YonV
 * The messages that move the board (TAC-BFT docs/DESIGN_C2_APP.md, Messaging
 * hooks) - a filed hook (tacbft_messaging_fnc_onFiled), run by the server the
 * frame after each message is filed:
 *
 *   a TIC          a card with the TIC broadcast flag, filed by a member of a
 *                  board squad: that squad's chip on (FUNC(srvTic))
 *   MOVE TO,       the thread's root: the squad's order on the board -
 *   HOLD AT        [column key, move|hold, "", time]; the Measure line names
 *                  the column (FUNC(columnFind))
 *   WILCO, CANTCO  in a MOVE TO or HOLD AT thread, from a member of the
 *                  ordered squad: the reply on its order; a WILCO also sets
 *                  the cell EN ROUTE (move) or HOLDING (hold), unless a status
 *                  was set there by hand
 *
 * Arguments:
 * 0: Thread <HASHMAP>
 * 1: Message <HASHMAP>
 * 2: Box ids <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [tacbft_c2_fnc_srvFiled] call tacbft_messaging_fnc_onFiled
 *
 * Public: No
 */

params [["_thread", createHashMap, [createHashMap]], ["_message", createHashMap, [createHashMap]]];

if (!isServer) exitWith {};
private _templateId = _message getOrDefault ["templateId", ""];
private _uid = _message getOrDefault ["fromUid", ""];
private _sender = allPlayers param [allPlayers findIf {getPlayerUID _x isEqualTo _uid}, objNull];
if (isNull _sender) exitWith {};
private _side = side group _sender;

// A TIC from a squad member lights the chip.
if (((([_templateId] call EFUNC(messaging,template)) getOrDefault ["broadcast", ""]) isEqualTo TIC_BROADCAST)) exitWith {
    [_sender, groupId group _sender, true] call FUNC(srvTic);
};

private _root = _thread getOrDefault ["rootTemplateId", ""];
if !(_root in [ORDER_MOVE, ORDER_HOLD]) exitWith {};
private _kind = [ORDER_KIND_HOLD, ORDER_KIND_MOVE] select (_root isEqualTo ORDER_MOVE);
private _board = [_side] call FUNC(srvBoard);
private _orders = _board get "orders";

// The order itself: the root's Squad and Measure lines.
private _rootId = (_thread getOrDefault ["messages", []]) param [0, ""];
private _rootMessage = (missionNamespace getVariable [QEGVAR(messaging,messages), createHashMap]) getOrDefault [_rootId, createHashMap];
private _payload = createHashMapFromArray (_rootMessage getOrDefault ["payload", []]);
private _rows = _board get "rows";
private _wanted = toUpper (_payload getOrDefault [ORDER_SQUAD_KEY, ""]);
private _row = _rows param [_rows findIf {(toUpper _x) isEqualTo _wanted}, ""];
if (_row isEqualTo "") exitWith {};
private _key = [_board, _payload getOrDefault [ORDER_MEASURE_KEY, ""], _row] call FUNC(columnFind);

if ((_message getOrDefault ["id", ""]) isEqualTo _rootId) exitWith {
    _orders set [_row, [_key, _kind, "", [] call FUNC(clock), _thread getOrDefault ["id", ""]]];
    [_side] call FUNC(srvBoardPublish);
};

// The squad's answer.
if !(_templateId in [REPLY_WILCO, REPLY_CANTCO]) exitWith {};
if !([_sender, _row] call FUNC(isMember)) exitWith {};
_orders set [_row, [_key, _kind, _templateId, [] call FUNC(clock), _thread getOrDefault ["id", ""]]];
if (_templateId isEqualTo REPLY_WILCO && _key isNotEqualTo "") then {
    [_side, _row, _key, [STATUS_HOLDING, STATUS_ENROUTE] select (_kind isEqualTo ORDER_KIND_MOVE), getPlayerUID _sender, false] call FUNC(srvSetStatus);
};
[_side] call FUNC(srvBoardPublish);
