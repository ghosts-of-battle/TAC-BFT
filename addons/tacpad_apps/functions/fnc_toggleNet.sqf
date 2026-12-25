#include "script_component.hpp"
/*
 * Author: YonV
 * Subscribes this player to one shared net, or takes him off it (2026-12-24),
 * and redraws the settings page it was pressed on.
 *
 * The subscription itself is the messaging addon's - see
 * tacbft_messaging_fnc_subscribe, which also persists it to the profile -
 * this only owns the press.
 *
 * Arguments:
 * 0: Net name, e.g. "HQ" <STRING>
 *
 * Return Value:
 * None
 *
 * Public: No
 */

params [["_net", "", [""]]];

if (_net == "" || {isNil QEFUNC(messaging,subscribe)}) exitWith {};

// Subscribed or not (user, 2026-12-24): one switch per net.
[_net] call EFUNC(messaging,subscribe);

{["settings", ["alerts"]] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
