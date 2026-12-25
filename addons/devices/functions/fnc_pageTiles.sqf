#include "script_component.hpp"
/*
 * Author: YonV
 * The apps a walking device has pages for, after MAP (DESIGN_OS.md 7.3): the
 * player's live tiles (EFUNC(tacpad_apps,tileData)) less the apps with no
 * walking page (GVAR(pageNone): ARTY, INTEL), then the apps with a page but
 * no tile (GVAR(pageProviders): SQUAD, SCANNER). Read by FUNC(overlayPageSet)
 * and FUNC(overlayTick) into GVAR(pageTiles).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Page entries, tile-shaped: [appId, kicker, qualifier, value, detail, state, icon] <ARRAY>
 *
 * Example:
 * GVAR(pageTiles) = [] call tacbft_devices_fnc_pageTiles
 *
 * Public: No
 */

private _out = [];
if (!isNil QEFUNC(tacpad_apps,tileData)) then {
    _out = ([] call EFUNC(tacpad_apps,tileData)) select {!((_x # 0) in GVAR(pageNone))};
};
{
    private _entries = [] call _y;
    if (isNil "_entries" || {!(_entries isEqualType [])}) then {continue};
    {
        private _id = _x param [0, ""];
        if (_id isEqualTo "" || {(_out findIf {(_x # 0) isEqualTo _id}) >= 0}) then {continue};
        _out pushBack _x;
    } forEach _entries;
} forEach GVAR(pageProviders);

_out
