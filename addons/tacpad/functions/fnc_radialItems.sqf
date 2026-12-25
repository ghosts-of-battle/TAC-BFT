#include "script_component.hpp"
/*
 * Author: YonV
 * The radial menu's items for a context: every item provider's answer, in
 * provider order (FUNC(registerRadial)). A provider that throws or answers
 * something else adds nothing.
 *
 * Arguments:
 * 0: Context <HASHMAP>
 *
 * Return Value:
 * Items, each [label, code, enabled, danger, icon, choices] - icon a texture
 * path, "" for the one the wheel picks by label (FUNC(radialOpen)); choices
 * [[label, code, enabled], ...], [] for none: an item with choices opens them
 * beside its segment on hover or press (FUNC(radialSub)) instead of running
 * its code <ARRAY>
 *
 * Example:
 * [_context] call tacbft_tacpad_fnc_radialItems
 *
 * Public: No
 */

params [["_context", createHashMap, [createHashMap]]];

private _providers = (values GVAR(radialItemProviders)) select {(_x # 1) isEqualType {}};
_providers sort true;
private _out = [];
{
    private _answer = [_context] call (_x # 1);
    if (isNil "_answer" || {!(_answer isEqualType [])}) then {continue};
    {
        _x params [["_label", "", [""]], ["_code", {}, [{}]], ["_enabled", true, [false]], ["_danger", false, [false]], ["_icon", "", [""]], ["_sub", [], [[]]]];
        if (_label isNotEqualTo "") then {_out pushBack [_label, _code, _enabled, _danger, _icon, _sub]};
    } forEach _answer;
} forEach _providers;

// BY SITUATION: on foot, vehicle crew and aircrew each lose the actions their
// seat has no use for (RADIAL_SEAT_HIDE), and what they pressed - a point, a
// track, a drawing or mark - the ones that state has no use for
// (RADIAL_STATE_HIDE, user, 2026-12-24: "present me for each radial menu in
// each state ... what you're putting on them").
private _seat = [] call FUNC(radialSeat);
private _hide = ((createHashMapFromArray RADIAL_SEAT_HIDE) getOrDefault [_seat, []])
    + ((createHashMapFromArray RADIAL_STATE_HIDE) getOrDefault [format [RADIAL_STATE_KEY, _seat, _context getOrDefault ["kind", RADIAL_KIND_POINT]], []]);
_out = _out select {!((_x # 0) in _hide)};

// A HOST WITH A DETAILS DRAWER (MAP FIRST, tacbft_devices_fnc_mfDetails) puts
// DETAILS first and opens it there; a provider's own DETAILS gives way.
private _details = uiNamespace getVariable [QGVAR(detailsHandler), {}];
if (_details isNotEqualTo {} && {(_context getOrDefault ["kind", RADIAL_KIND_POINT]) isNotEqualTo RADIAL_KIND_POINT}) then {
    _out = _out select {(_x # 0) isNotEqualTo RADIAL_DETAILS};
    _out insert [0, [[RADIAL_DETAILS, _details, true, false, "", []]]];
};

_out
