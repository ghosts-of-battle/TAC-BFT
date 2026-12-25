#include "script_component.hpp"
/*
 * Author: YonV
 * The radial menu's items for a track (docs/new/PLAN_ATAK_STYLE.md step 2):
 * the same actions a tap on it offers (FUNC(menuActions)). One that is a page
 * of the tap menu - DETAILS, MARKER - opens that page by the track; the rest
 * run as the menu runs them (FUNC(act)). On a man, CALL is added when the
 * "dial" call hook is there (TAC-VOIP; step 11).
 *
 * Arguments:
 * 0: Context <HASHMAP>
 *
 * Return Value:
 * Items [label, code, enabled, danger] <ARRAY>
 *
 * Example:
 * [_context] call tacbft_bft_fnc_radialItems
 *
 * Public: No
 */

params [["_context", createHashMap, [createHashMap]]];

if ((_context getOrDefault ["kind", ""]) isNotEqualTo RADIAL_KIND_TRACK) exitWith {[]};
private _hit = _context getOrDefault ["target", []];

private _items = ([_hit] call FUNC(menuActions)) apply {
    _x params ["_act", "_label", "_enabled"];
    private _code = if (_act in RADIAL_PAGE_ACTS) then {
        compile format ["params ['_context']; [_context get 'map', _context get 'target', _context get 'screen', %1] call %2", str _act, QFUNC(menuOpen)]
    } else {
        compile format ["params ['_context']; [%1, _context get 'target'] call %2", str _act, QFUNC(act)]
    };
    [_label, _code, _enabled, _act isEqualTo ACT_CLEAR]
};

// CALL on a living player who is not you, when a mod has added calling (the
// "dial" call hook - TAC-VOIP); without it there is no CALL.
private _unit = _hit param [2, objNull];
if ("dial" in EGVAR(tacpad,callHooks) && {_unit isEqualType objNull} && {_unit isKindOf "CAManBase"}) then {
    _items pushBack [RADIAL_CALL, {
        params ["_context"];
        [[(_context get "target") # 2]] call (EGVAR(tacpad,callHooks) getOrDefault ["dial", {}]);
    }, alive _unit && isPlayer _unit && _unit isNotEqualTo (call CBA_fnc_currentUnit), false];
};
_items
