#include "script_component.hpp"
/*
 * Author: YonV
 * The radial menu's items this addon gives (docs/new/PLAN_ATAK_STYLE.md):
 * - anything pressed: R&B FROM ME, a range and bearing line from the player to
 *   it, following it when it is a unit (step 7); NAV TO it (step 8) and ADD
 *   TO NAV beside it, the point on the end of the route (FUNC(navAdd)); POINT
 *   HERE, a pointer your squad sees for a few seconds (FUNC(srvPoint))
 * - a point on the map: DROP HERE, the player's last DROP MARK mark
 *   (FUNC(quickDrop), step 6) - on a list host it opens DROP MARK on the point
 *   (QGVAR(dropWanted)); ADD MEASURE HERE, a new marker there in
 *   the bar for its CONTROL (C2's item, step 17)
 * - a drawing (step 2): EDIT loads it into the draw bar, opening the bar
 *   (FUNC(barOpenWith)); CONTROL, the same, for its control (step 17); DELETE
 *   takes it off its channel - all only for one the player may edit
 *   (FUNC(canEdit))
 * - a marker: CALL FOR FIRE and MEDEVAC open their card on its grid; TEMPLATE
 *   opens the template picker and the card picked takes its grid - for
 *   anyone, with messaging loaded
 * ADD MEASURE HERE and CONTROL only where control measures exist.
 *
 * Arguments:
 * 0: Context <HASHMAP>
 *
 * Return Value:
 * Items [label, code, enabled, danger] <ARRAY>
 *
 * Example:
 * [_context] call tacbft_draw_fnc_radialItems
 *
 * Public: No
 */

params [["_context", createHashMap, [createHashMap]]];

private _kind = _context getOrDefault ["kind", ""];
// The line from here goes on the next press (FUNC(rbClearTemp)).
private _out = [["RANGE LINE FROM ME", {
    params ["_context"];
    [] call FUNC(rbClearTemp);
    [call CBA_fnc_currentUnit, [_context] call FUNC(radialEnd)] call FUNC(rbAdd);
    private _lines = missionNamespace getVariable [QGVAR(rbLines), []];
    if (_lines isNotEqualTo []) then {GVAR(rbTemp) = _lines select -1};
}, true, false], ["NAV TO", {
    params ["_context"];
    [[_context] call FUNC(radialEnd)] call FUNC(navSet);
}, true, false]];
// ADD TO NAV beside NAV TO, always (user, 2026-12-24: "Why isn't that button
// next to the nav too?"; "instead of putting the nav2 and the additional nav
// marker next to each other, you completely remove the additional nav
// marker" - it was only there with a route already set). With no route it
// starts one (FUNC(navAdd)).
_out pushBack ["ADD TO NAV", {
    params ["_context"];
    [[_context] call FUNC(radialEnd)] call FUNC(navAdd);
}, true, false];
// POINT HERE: a pointer your squad sees for a few seconds (FUNC(srvPoint)).
_out pushBack [RADIAL_POINT, {
    params ["_context"];
    private _end = [_context] call FUNC(radialEnd);
    private _at = [_end] call FUNC(rbPos);
    if (_at isNotEqualTo []) then {[player, _at] remoteExecCall [QFUNC(srvPoint), SERVER_OWNER]};
}, true, false];

// C2's items (the plan's app table), where control measures exist: they are
// the bar's CONTROL, so they open the bar (FUNC(barOpenWith)).
private _measures = !isNil QEFUNC(bft,measureTypes) && {count ([] call EFUNC(bft,measureTypes)) > 0};

if (_kind isEqualTo RADIAL_KIND_POINT) then {
    _out pushBack ["DROP HERE", {
        params ["_context"];
        private _pos = _context get "pos";
        // A list host (HOST_LIST: the ATAK; user, 2026-12-24: "The drop here
        // should at least open up the drop menu thing") opens DROP MARK on
        // this point (FUNC(quickPanel)); elsewhere it drops at once.
        if (HOST_LIST) exitWith {
            uiNamespace setVariable [QGVAR(quickAt), [_pos # 0, _pos # 1]];
            [QGVAR(dropWanted), [_pos]] call CBA_fnc_localEvent;
        };
        [_pos] call FUNC(quickDrop);
    }, true, false];
    if (_measures) then {
        _out pushBack [RADIAL_ADD_MEASURE, {
            params ["_context"];
            private _pos = _context get "pos";
            [createHashMapFromArray [["id", ""], ["kind", KIND_MARKER], ["points", [[_pos # 0, _pos # 1]]], ["icon", RADIAL_MEASURE_ICON]]] call FUNC(barOpenWith);
        }, true, false];
    };
};

if (_kind isEqualTo RADIAL_KIND_DRAW) then {
    private _mine = [player, _context getOrDefault ["target", createHashMap]] call FUNC(canEdit);
    _out pushBack ["EDIT", {
        params ["_context"];
        [_context get "target"] call FUNC(barOpenWith);
    }, _mine, false];
    if (_measures && {((_context getOrDefault ["target", createHashMap]) getOrDefault ["kind", ""]) in [KIND_LINE, KIND_FREE, KIND_RECT, KIND_CIRCLE]}) then {
        _out pushBack [RADIAL_CONTROL, {
            params ["_context"];
            [_context get "target"] call FUNC(barOpenWith);
        }, _mine, false];
    };
    // A marker: tasking against it (user, 2026-12-24) - CALL FOR FIRE and
    // MEDEVAC open their card on its grid, TEMPLATE opens the picker and the
    // card picked takes its grid.
    private _target = _context getOrDefault ["target", createHashMap];
    if ((_target getOrDefault ["kind", ""]) isEqualTo KIND_MARKER && {!isNil QEFUNC(tacpad,composeOpen)}) then {
        _out pushBack [RADIAL_CFF, {
            params ["_context"];
            private _item = _context get "target";
            private _at = (_item getOrDefault ["points", []]) param [0, []];
            ["", TEMPLATE_CFF, false, "", [[FIELD_CFF_GRID, _at], [FIELD_CFF_DESC, _item getOrDefault ["text", ""]]]] call EFUNC(tacpad,composeOpen);
        }, true, false];
        _out pushBack [RADIAL_MEDEVAC, {
            params ["_context"];
            private _at = ((_context get "target") getOrDefault ["points", []]) param [0, []];
            ["", TEMPLATE_MEDEVAC, false, "", [[FIELD_MEDEVAC_GRID, _at]]] call EFUNC(tacpad,composeOpen);
        }, true, false];
        _out pushBack [RADIAL_TEMPLATE, {
            params ["_context"];
            private _at = ((_context get "target") getOrDefault ["points", []]) param [0, []];
            ["", "", true, "", [], _at] call EFUNC(tacpad,composeOpen);
        }, true, false];
    };
    _out pushBack ["DELETE", {
        params ["_context"];
        private _item = _context get "target";
        private _id = _item get "id";
        if ((_item getOrDefault ["channel", ""]) isEqualTo CHANNEL_MINE) then {
            [_id] call FUNC(mineSave);
        } else {
            [player, _id] remoteExecCall [QFUNC(srvItemDelete), SERVER_OWNER];
        };
        if ((([] call FUNC(barState)) getOrDefault ["edit", ""]) isEqualTo _id) then {
            [] call FUNC(barCancel);
        };
    }, _mine, true];
};

_out
