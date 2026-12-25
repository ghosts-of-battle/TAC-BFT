#include "script_component.hpp"
/*
 * Author: YonV
 * THE KEYS ON TWO FLIGHT PANELS (user, 2026-12-24; FUNC(overlayPair)) - the
 * panel with the F keys shows the apps, the other one the map:
 *
 *     F1-F4             the F-key panel: the apps set for the flight panels'
 *                       keys (SETTINGS > KEYS; F1 TAC//MSG, F2 FLIGHT, F3
 *                       RADIO by default), as on one panel. The
 *                       app shown stays on its key pressed again: this panel
 *                       always shows an app
 *     the arrow keys    the F-key panel's arrows ("the message reader with
 *     (F5-F8)           the arrow keys being able to expand it and read down,
 *                       scroll up and down"): up / down move its pick or
 *                       scroll it, left BACK (from the pick in full to its
 *                       list), right DEEPER (the pick in full). A message
 *                       in full puts its thread's quick replies on F1-F4,
 *                       listed under it; BACK gives the keys back to the
 *                       apps (FUNC(sideReplies))
 *     Shift + F1 / F2   the map panel's map zoom in / out
 *     Shift + F3 / F4   the F-key panel's app before / after (ORDER_CYCLE,
 *                       FUNC(appOrder))
 *     Alt + F1-F4       the map panel's four keys, their own keybinds
 *                       (KEY_PANEL_ARROWS): zoom out, zoom in, the map layer
 *                       set for it (tacbft_devices_mapKey3, height shading by
 *                       default), the app set for it (tacbft_devices_mapKey4)
 *                       on the F-key panel
 *
 * A question waiting takes F1-F4 and left / right before this
 * (FUNC(overlayButton)).
 *
 * Arguments:
 * 0: Key index - 0..3 F1..F4, KEY_INDEX_UP, _DOWN, _LEFT, _RIGHT,
 *    KEY_INDEX_F5..KEY_INDEX_F5 + 3 Shift + F1..F4 <NUMBER>
 * 1: The map panel's keys (Alt + F1-F4), not the F-key panel's arrows <BOOL> (optional, default false)
 *
 * Return Value:
 * Handled <BOOL>
 *
 * Example:
 * [KEY_INDEX_RIGHT] call tacbft_devices_fnc_sideKey
 *
 * Public: No
 */

params [["_index", -1, [0]], ["_mapKeys", false, [false]]];

private _pair = [] call FUNC(overlayPair);
if (_pair isEqualTo []) exitWith {false};
_pair params ["_appSlot", "_mapSlot"];
private _page = GVAR(pages) param [_appSlot, PAGE_MAP];
private _picks = GVAR(sidePicks) getOrDefault [_page, 0];
// An app on the F-key panel; REPORTS has no page, TAC//MSG opens on its cards.
private _fnc_show = {
    params ["_app"];
    if (_app isEqualTo "") exitWith {false};
    if (_app isEqualTo REPORTS_APP) exitWith {
        ["", "", true] call EFUNC(tacpad,composeOpen);
        true
    };
    [_appSlot, _app] call FUNC(overlayPageSet)
};

// THE MAP PANEL'S KEYS (Alt + F1-F4). The boot screen takes no key (FUNC(boot)).
if (_mapKeys) exitWith {
    if (CBA_missionTime < GVAR(bootUntil)) exitWith {true};
    switch (_index) do {
        case KEY_INDEX_UP;
        case KEY_INDEX_DOWN: {
            [[KEY_INDEX_DOWN, KEY_INDEX_UP] select (_index isEqualTo KEY_INDEX_DOWN), _mapSlot] call FUNC(overlayZoom)
        };
        case KEY_INDEX_LEFT: {
            [GVAR(mapKey3)] call FUNC(mapLayerToggle);
            true
        };
        case KEY_INDEX_RIGHT: {
            [GVAR(mapKey4)] call _fnc_show
        };
        default {false};
    }
};

// THE F-KEY PANEL'S ARROWS (the arrow keys).
if (_index in [KEY_INDEX_UP, KEY_INDEX_DOWN, KEY_INDEX_LEFT, KEY_INDEX_RIGHT]) exitWith {
    switch (_index) do {
        case KEY_INDEX_UP;
        case KEY_INDEX_DOWN: {
            private _step = [-1, 1] select (_index isEqualTo KEY_INDEX_DOWN);
            // THE PICKED RADIO IN FULL (TFAR, ACRE; FUNC(radioList)): up / down
            // its channel, up the next.
            private _radios = [[], [] call FUNC(netChannels)] select (GVAR(sideDeep) && _page isEqualTo RADIO_PANE_APP);
            (_radios param [GVAR(listPick) getOrDefault [_page, 0], []]) params [["_short", ""], ["_radio", ""], ["_chips", []]];
            if (_chips isNotEqualTo []) exitWith {
                private _at = _chips findIf {_x # 1};
                private _next = _chips param [((_at - _step) max 0) min (count _chips - 1), []];
                [_radio, _next param [4, 0]] call EFUNC(common,radioSetChannel);
                [] call FUNC(overlayTick);
                true
            };
            // A page with keys of its own and nothing to pick (JUMP: UP RED,
            // DOWN GREEN; GVAR(pageKeys)).
            private _pageKey = (([_appSlot] call (GVAR(pageKeys) getOrDefault [_page, {[]}])) select {(_x # 0) isEqualTo (["UP", "DOWN"] select (_step > 0))}) param [0, []];
            if (!GVAR(sideDeep) && _picks isEqualTo 0 && _pageKey isNotEqualTo []) exitWith {
                [_appSlot] call (_pageKey # 2);
                GVAR(pageTilesNext) = 0;
                [] call FUNC(overlayTick);
                true
            };
            if (!GVAR(sideDeep) && _page isNotEqualTo PAGE_MAP && _picks > 0) then {
                if (_page isEqualTo MSG_APP) then {
                    GVAR(msgPick) set [_appSlot, (((GVAR(msgPick) param [_appSlot, 0]) + _step) max 0) min (_picks - 1)];
                } else {
                    GVAR(listPick) set [_page, (((GVAR(listPick) getOrDefault [_page, 0]) + _step) max 0) min (_picks - 1)];
                };
            } else {
                GVAR(sideScroll) = (GVAR(sideScroll) + _step) max 0;
            };
            [] call FUNC(overlayTick);
            true
        };
        case KEY_INDEX_LEFT: {
            if (GVAR(sideDeep)) then {
                GVAR(sideDeep) = false;
                GVAR(sideScroll) = 0;
                [false] call FUNC(sideReplies);
                [] call FUNC(overlayTick);
            };
            true
        };
        case KEY_INDEX_RIGHT: {
            if (!GVAR(sideDeep) && _page isNotEqualTo PAGE_MAP && _picks > 0) then {
                GVAR(sideDeep) = true;
                GVAR(sideScroll) = 0;
                [_page isEqualTo MSG_APP, _appSlot] call FUNC(sideReplies);
                [] call FUNC(overlayTick);
            };
            true
        };
        default {false};
    }
};

switch (true) do {
    // F1-F4: the apps set for them.
    case (_index >= 0 && _index < BUTTON_F_COUNT): {
        private _app = ([_appSlot] call FUNC(keyValues)) param [_index, ""];
        [_app] call _fnc_show;
        true
    };
    case (_index in [SIDE_KEY_APP_PREV, SIDE_KEY_APP_NEXT]): {
        private _cycle = ([ORDER_CYCLE] call FUNC(appOrder)) select {_x in PAGE_LIST && _x isNotEqualTo PAGE_MAP};
        private _count = count _cycle;
        if (_count isEqualTo 0) exitWith {true};
        private _at = _cycle find _page;
        private _next = if (_at < 0) then {0} else {(_at + ([-1, 1] select (_index isEqualTo SIDE_KEY_APP_NEXT)) + _count) mod _count};
        [_appSlot, _cycle select _next] call FUNC(overlayPageSet);
        true
    };
    case (_index in [SIDE_KEY_ZOOM_IN, SIDE_KEY_ZOOM_OUT]): {
        [[KEY_INDEX_DOWN, KEY_INDEX_UP] select (_index isEqualTo SIDE_KEY_ZOOM_IN), _mapSlot] call FUNC(overlayZoom)
    };
    default {false};
}
