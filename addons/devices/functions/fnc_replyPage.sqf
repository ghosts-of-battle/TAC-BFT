#include "script_component.hpp"
/*
 * Author: YonV
 * Shift + up / down: what the up / down of the page shown do
 * (FUNC(overlayPageKey)); while a question waits, pages the quick replies on the walking view (owner,
 * 2026-12-06: "key bind and up down to page the quick replies"), when a
 * question has more answers than the four app keys hold
 * (tacbft_tacpad_fnc_askKey).
 *
 * Arguments:
 * 0: Step, -1 up or 1 down <NUMBER>
 *
 * Return Value:
 * Handled <BOOL>
 *
 * Example:
 * [1] call tacbft_devices_fnc_replyPage
 *
 * Public: No
 */

params [["_step", 1, [0]]];

if (isNull (uiNamespace getVariable [QGVAR(overlayDisplay), displayNull])) exitWith {false};

private _index = [KEY_INDEX_UP, KEY_INDEX_DOWN] select (_step > 0);
if (!isNil QEFUNC(tacpad,askKey) && {[_index] call EFUNC(tacpad,askKey)}) exitWith {
    [] call FUNC(overlayTick);
    true
};
[_index] call FUNC(overlayPageKey)
