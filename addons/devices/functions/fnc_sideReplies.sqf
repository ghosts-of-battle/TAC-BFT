#include "..\script_component.hpp"
/*
 * Author: YonV
 * Two flight panels: a message read in full puts its thread's quick replies
 * on F1-F4, BACK gives the keys back to the apps (user, 2026-12-24: "when
 * I'm in a message, at the bottom of the message, I want some quick replies
 * that use the F1, F2, F3, F4"; "when I go back out to the message menu ...
 * F1, F2, F3 needs to go back to being apps"). The keys are
 * tacbft_tacpad_fnc_askThread's; FUNC(sidePage) lists them under the message.
 *
 * Arguments:
 * 0: Up (true) or down (false) <BOOL>
 * 1: The app panel's slot (FUNC(overlayPair)) <NUMBER> (optional, default -1)
 *
 * Return Value:
 * None
 *
 * Example:
 * [true, 0] call tacbft_devices_fnc_sideReplies
 *
 * Public: No
 */
params [["_up", false, [false]], ["_slot", -1, [0]]];

if (isNil QEFUNC(tacpad,askThread)) exitWith {};
if (!_up || _slot < 0) exitWith {[""] call EFUNC(tacpad,askThread)};
private _threads = [] call FUNC(msgThreads);
if (_threads isEqualTo []) exitWith {};
private _row = _threads select (((GVAR(msgPick) param [_slot, 0]) max 0) min (count _threads - 1));
[_row getOrDefault ["threadId", ""], toUpper (_row getOrDefault ["subject", ""])] call EFUNC(tacpad,askThread);
