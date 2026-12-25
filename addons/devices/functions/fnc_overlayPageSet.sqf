#include "script_component.hpp"
/*
 * Author: YonV
 * Shows a page on a walking-view device: MAP - the BFT - or an app's
 * (FUNC(overlayPage)). An app with no page on this device is not shown.
 *
 * Arguments:
 * 0: Walking-view slot (FUNC(overlaySlot)) <NUMBER>
 * 1: PAGE_MAP or an app id <STRING>
 *
 * Return Value:
 * Shown <BOOL>
 *
 * Example:
 * [0, "squad"] call tacbft_devices_fnc_overlayPageSet
 *
 * Public: No
 */

params [["_slot", -1, [0]], ["_page", PAGE_MAP, [""]]];

if (_slot < 0) exitWith {false};
GVAR(pageTiles) = [] call FUNC(pageTiles);
GVAR(pageTilesNext) = CBA_missionTime + PAGE_TILES_PERIOD;
if !(_page in PAGE_LIST) exitWith {false};

// A page set any other way ends a quick look (FUNC(lookStart)).
GVAR(look) = [];
// A new page starts on its list, at the top (FUNC(sideKey)).
if ((GVAR(pages) param [_slot, PAGE_MAP]) isNotEqualTo _page) then {
    if (GVAR(sideDeep)) then {[false] call FUNC(sideReplies)};
    GVAR(sideDeep) = false;
    GVAR(sideScroll) = 0;
};
GVAR(pages) set [_slot, _page];
[] call FUNC(overlayTick);
true
