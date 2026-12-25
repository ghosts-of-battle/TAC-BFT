#include "script_component.hpp"
/*
 * Author: YonV
 * The walking devices' NAV page (docs/new/PLAN_ATAK_STYLE.md step 18: the
 * small devices get readouts only), under its arrow (FUNC(navPageArrow)):
 *
 *     NAV           the target's name, or NO NAV TARGET
 *     range         and bearing to it, from you
 *     INTERCEPT     a moving unit: range, bearing and time to where you
 *                   meet him
 *     SELECTED      what was selected last on MAP FIRST (GVAR(navSelected)),
 *                   its range and bearing
 *     HOSTILE MARKS the nearest you can read, nearest first: type, range
 *                   and bearing
 *
 * Arguments:
 * 0: The page's entry (unused) <ARRAY>
 * 1: Lines of text the page has room for <NUMBER>
 * 2: Slot (unused) <NUMBER>
 * 3: Text colour <ARRAY>
 * 4: Dim colour <ARRAY>
 *
 * Return Value:
 * The page's lines, structured text <ARRAY>
 *
 * Example:
 * [_entry, 12, 0, _ink, _dim] call tacbft_devices_fnc_navPageView
 *
 * Public: No
 */

params ["", ["_room", 0, [0]], "", ["_ink", [], [[]]], ["_dim", [], [[]]]];

if (isNil QEFUNC(draw,rbText) || {isNil QEFUNC(draw,items)}) exitWith {[]};
private _fnc_hex = {[_this] call EFUNC(tacpad,hexOf)};
private _fnc_safe = {[_this] call EFUNC(tacpad,xmlSafe)};
private _me = getPosASL (call CBA_fnc_currentUnit);
_me = [_me # 0, _me # 1];
private _fnc_rb = {
    format ["<t font='%1' color='%2'>%3</t>", FONT_MONO, _ink call _fnc_hex, ([_me, _this] call EFUNC(draw,rbText)) call _fnc_safe]
};
private _fnc_dim = {format ["<t color='%1'>%2</t>", _dim call _fnc_hex, _this call _fnc_safe]};

// The NAV TO target.
private _nav = missionNamespace getVariable [QEGVAR(draw,navTo), []];
private _at = [_nav] call EFUNC(draw,rbPos);
private _name = NAV_PAGE_NONE;
if (_at isNotEqualTo []) then {
    _name = if (_nav isEqualType objNull) then {name _nav} else {mapGridPosition _at};
};
private _lines = [
    format ["<t font='RobotoCondensedBold' color='%1'>%2</t>%3%4", _ink call _fnc_hex, NAV_PAGE_TITLE, NAV_PAGE_TEXT_GAP, _name call _fnc_dim]
];
if (_at isNotEqualTo []) then {_lines pushBack (_at call _fnc_rb)};
// The time to it at your own speed (tacbft_draw_fnc_navEta), "" standing.
private _eta = if (isNil QEFUNC(draw,navEta)) then {""} else {[_nav] call EFUNC(draw,navEta)};
if (_eta isNotEqualTo "") then {
    _lines pushBack format ["<t font='%1' color='%2'>%3</t>", FONT_MONO, _ink call _fnc_hex, _eta call _fnc_safe];
};
// A moving unit: where you meet him (tacbft_draw_fnc_interceptText).
private _intercept = ([_nav] call EFUNC(draw,interceptText)) select 0;
if (_intercept isNotEqualTo "") then {
    _lines pushBack format ["<t font='%1' color='%2'>%3</t>", FONT_MONO, _ink call _fnc_hex, _intercept call _fnc_safe];
};

// What MAP FIRST selected last.
GVAR(navSelected) params [["_title", "", [""]], ["_end", []]];
private _picked = [];
if (_end isNotEqualTo []) then {_picked = [_end] call EFUNC(draw,rbPos)};
if (_picked isNotEqualTo []) then {
    _lines pushBack (format [NAV_PAGE_SELECTED, _title] call _fnc_dim);
    _lines pushBack (_picked call _fnc_rb);
};

// The nearest hostile marks.
private _keyed = [];
{
    if ((_x getOrDefault ["kind", ""]) isNotEqualTo NAV_PAGE_KIND_MARKER || {(_x getOrDefault ["colourKey", ""]) isNotEqualTo NAV_PAGE_HOSTILE_KEY}) then {continue};
    private _point = (_x getOrDefault ["points", []]) param [0, []];
    if (count _point < 2) then {continue};
    _keyed pushBack [_me distance2D _point, _forEachIndex, _x, [_point # 0, _point # 1]];
} forEach ([] call EFUNC(draw,items));
_keyed sort true;
_lines pushBack (NAV_PAGE_HOSTILE call _fnc_dim);
private _shown = ((_room - count _lines) max 1) min NAV_PAGE_HOSTILE_MAX;
{
    _x params ["", "", "_item", "_point"];
    private _label = _item getOrDefault ["text", ""];
    if (_label isEqualTo "") then {
        private _icon = _item getOrDefault ["icon", ""];
        _label = if ((_icon select [0, 2]) isEqualTo NAV_PAGE_HOSTILE_PREFIX) then {
            (toUpper (_icon select [2])) splitString "_" joinString " "
        } else {NAV_PAGE_MARK};
    };
    _lines pushBack format ["<t color='%1'>%2</t>%3%4", _ink call _fnc_hex, _label call _fnc_safe, NAV_PAGE_TEXT_GAP, _point call _fnc_rb];
} forEach (_keyed select [0, _shown]);
if (_keyed isEqualTo []) then {_lines pushBack (NAV_PAGE_HOSTILE_NONE call _fnc_dim)};
_lines
