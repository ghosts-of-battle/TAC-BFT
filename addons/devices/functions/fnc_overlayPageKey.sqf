#include "script_component.hpp"
/*
 * Author: YonV
 * What Shift + up / down and Alt + the wheel do inside the page a walking
 * device shows: on MSG the pick goes up or down its thread list
 * (FUNC(overlayMsg)); on a page an app gave keys (GVAR(pageKeys): TIMER's stop /
 * start, SQUAD's filter) what the app says. The plain arrows are the quick looks
 * (FUNC(overlayButton)).
 *
 * Arguments:
 * 0: KEY_INDEX_UP or KEY_INDEX_DOWN <NUMBER>
 *
 * Return Value:
 * Handled <BOOL>
 *
 * Example:
 * [6] call tacbft_devices_fnc_overlayPageKey
 *
 * Public: No
 */

params [["_index", -1, [0]]];

// On two panels the app panel's page (FUNC(overlayPageSlot)).
private _slot = [] call FUNC(overlayPageSlot);
if (_slot < 0 || GVAR(radioOpen) || CBA_missionTime < GVAR(bootUntil)) exitWith {false};
private _page = GVAR(pages) param [_slot, PAGE_MAP];
private _name = ["UP", "DOWN"] select (_index isEqualTo KEY_INDEX_DOWN);
private _key = (([_slot] call (GVAR(pageKeys) getOrDefault [_page, {[]}])) select {(_x # 0) isEqualTo _name}) param [0, []];
if (_key isNotEqualTo []) exitWith {
    [_slot] call (_key # 2);
    // Read the page again now, not at the next period.
    GVAR(pageTilesNext) = 0;
    [] call FUNC(overlayTick);
    true
};
if (_page isNotEqualTo MSG_APP) exitWith {false};
GVAR(msgPick) set [_slot, ((GVAR(msgPick) param [_slot, 0]) + ([-1, 1] select (_index isEqualTo KEY_INDEX_DOWN))) max 0];
[] call FUNC(overlayTick);
true
