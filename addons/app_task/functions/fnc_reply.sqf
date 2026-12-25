#include "script_component.hpp"
/*
 * Author: YonV
 * Sends a reply card into a tasking's thread and draws the page again.
 *
 * Arguments:
 * 0: Thread id <STRING>
 * 1: Card id <STRING>
 * 2: Its text, "" for none <STRING> (optional, default "")
 *
 * Return Value:
 * Sent <BOOL>
 *
 * Example:
 * ["T0007", "wilco"] call tacbft_app_task_fnc_reply
 *
 * Public: No
 */

params [["_thread", "", [""]], ["_card", "", [""]], ["_text", "", [""]]];

([_card, [[], [[TEXT_FIELD, _text]]] select (_text isNotEqualTo ""), [], _thread] call EFUNC(messaging,submit)) params ["_sent"];
{[TASK_APP] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
_sent
