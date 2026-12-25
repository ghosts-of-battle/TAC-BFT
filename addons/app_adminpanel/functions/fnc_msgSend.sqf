#include "script_component.hpp"
/*
 * Author: YonV
 * Sends the message box's line through the server (FUNC(srvMsg)), which names
 * the sender and decides who may be reached.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_app_adminpanel_fnc_msgSend
 *
 * Public: No
 */

private _text = trim GVAR(msgText);
if (_text isEqualTo "") exitWith {};
[GVAR(msgTo), _text] remoteExecCall [QFUNC(srvMsg), SERVER_ID];
GVAR(msgText) = "";
[] call FUNC(msgRedraw);
