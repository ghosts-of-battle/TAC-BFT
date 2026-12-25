#include "script_component.hpp"
/*
 * Author: YonV
 * Shift + right / left on the walking MSG page (docs/new/DESIGN_OS.md 9a,
 * 3.3): right puts the picked thread's quick replies on the keys, left takes
 * them down (tacbft_tacpad_fnc_askThread). Not on the MSG page: not handled.
 *
 * Arguments:
 * 0: Up (true, Shift + right) or down (false, Shift + left) <BOOL>
 *
 * Return Value:
 * Handled <BOOL>
 *
 * Example:
 * [true] call tacbft_devices_fnc_msgReply
 *
 * Public: No
 */

params [["_up", true, [true]]];

if (isNull (uiNamespace getVariable [QGVAR(overlayDisplay), displayNull])) exitWith {false};
if (isNil QEFUNC(tacpad,askThread) || {GVAR(overlayUp) isEqualTo []}) exitWith {false};
// The key's device, or on two panels the app panel (FUNC(overlayPageSlot)).
private _slot = [] call FUNC(overlayPageSlot);
if (_slot < 0 || {(GVAR(pages) param [_slot, PAGE_MAP]) isNotEqualTo MSG_APP}) exitWith {false};

if (!_up) exitWith {
    [""] call EFUNC(tacpad,askThread);
    [] call FUNC(overlayTick);
    true
};
private _threads = [] call FUNC(msgThreads);
if (_threads isEqualTo []) exitWith {true};
private _row = _threads select (((GVAR(msgPick) param [_slot, 0]) max 0) min (count _threads - 1));
[_row getOrDefault ["threadId", ""], toUpper (_row getOrDefault ["subject", ""])] call EFUNC(tacpad,askThread);
[] call FUNC(overlayTick);
true
