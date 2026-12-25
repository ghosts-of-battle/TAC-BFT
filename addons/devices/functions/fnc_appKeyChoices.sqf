#include "script_component.hpp"
/*
 * Author: YonV
 * What a device app key may open, and the names: TAC-BFT's built-in apps
 * (SOFT_KEY_IDS / SOFT_KEY_NAMES, fixed so the settings' default indices hold),
 * the apps with no walking page and the map tools for a tablet's keys
 * (TABLET_KEY_IDS, TOOL_KEY_IDS), then every app declared with key = 1 in
 * CfgTacbftApps (tacbft_tacpad_fnc_appConfig; on a tablet's keys menu = 1 too).
 * Read in preInit by the key settings and by SETTINGS > KEYS, so both offer the
 * same list.
 *
 * Arguments:
 * 0: With the map tools <BOOL> (optional, default false)
 *
 * Return Value:
 * [ids, names] <ARRAY>
 *
 * Example:
 * ([true] call tacbft_devices_fnc_appKeyChoices) params ["_ids", "_names"]
 *
 * Public: No
 */

params [["_tools", false, [false]], ["_looks", false, [false]]];

private _ids = +SOFT_KEY_IDS;
private _names = +SOFT_KEY_NAMES;
if (_tools) then {
    _ids append (TABLET_KEY_IDS + TOOL_KEY_IDS);
    _names append (TABLET_KEY_NAMES + TOOL_KEY_NAMES);
    // SQUAD is the tablet bar's button, on none of its keys.
    private _at = _ids find TABLET_SQUAD_APP;
    if (_at > -1) then {
        _ids deleteAt _at;
        _names deleteAt _at;
    };
} else {
    // The walking pages no tablet has (FLIGHT).
    _ids append WALK_KEY_IDS;
    _names append WALK_KEY_NAMES;
};
if (_looks) then {
    // A quick look holds a page up, and REPORTS has none.
    private _at = _ids find REPORTS_APP;
    if (_at > -1) then {
        _ids deleteAt _at;
        _names deleteAt _at;
    };
    _ids append LOOK_PAGE_IDS;
    _names append LOOK_PAGE_NAMES;
};
{
    _x params ["_id", "_name", "_menu", "_key"];
    if ((_key || {_tools && _menu}) && {!(_id in _ids)}) then {
        _ids pushBack _id;
        _names pushBack _name;
    };
} forEach ([true] call EFUNC(tacpad,appConfig));
[_ids, _names]
