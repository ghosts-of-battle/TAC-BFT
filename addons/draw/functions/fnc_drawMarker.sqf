#include "script_component.hpp"
/*
 * Author: YonV
 * A marker item: its icon at S M L and its direction, its text to the right,
 * and its information round the icon (DESIGN_BFT_UI.md section 14, "Marker
 * information"; Metis Marker's field order, read only):
 *
 *     echelon            above the icon, with + - or ± after it
 *     designation        left of the icon
 *     higher formation   right of the icon
 *     additional         right, above the higher formation
 *     date-time group    under the icon
 *     condition          a bar under the icon: green, yellow, red
 *     HQ                 a staff down from the icon's bottom left
 *     planned            a dashed frame round the icon
 *     direction          an arrow out from the icon when it points somewhere
 *
 * info = [[identity, planned, hq], [icon, mod1, mod2], [echelon, reinforced,
 * reduced], designation, additional, higher, condition, [dtg, zone, short],
 * direction]
 *
 * Arguments:
 * 0: Map control <CONTROL>
 * 1: Item <HASHMAP>
 * 2: Alpha <NUMBER>
 * 3: Metres per pixel <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_map, _item, 1, _mpp] call tacbft_draw_fnc_drawMarker
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]], ["_item", createHashMap, [createHashMap]], ["_alpha", 1, [0]], ["_mpp", 1, [0]]];

private _pos = (_item get "points") # 0;
private _rgba = +(_item getOrDefault ["colour", [1, 1, 1, 1]]);
_rgba set [3, (_rgba # 3) * _alpha];
private _factor = ((SIZES) param [(SIZES) findIf {(_x # 0) isEqualTo (_item getOrDefault ["size", SIZE_DEFAULT])}, ["M", 1]]) # 1;
// Smaller with the map zoomed out (tacbft_common_fnc_markScale).
private _k = [_map] call EFUNC(common,markScale);
private _px = MARKER_PX * _factor * _k;
private _dir = _item getOrDefault ["dir", 0];
private _icon = getText (configFile >> "CfgMarkers" >> (_item getOrDefault ["icon", ""]) >> "icon");
_map drawIcon [_icon, _rgba, [_pos # 0, _pos # 1], _px, _px, _dir, "", 0];
private _half = _px / 2 * _mpp;
[_map, [(_pos # 0) + _half, _pos # 1], _item getOrDefault ["text", ""], _rgba, TEXT_PX * _k, "right"] call FUNC(drawText);

private _info = _item getOrDefault ["info", []];
if (_info isEqualTo []) exitWith {};
_info params [["_frame", [], [[]]], ["_parts", [], [[]]], ["_echelon", [], [[]]], ["_designation", "", [""]], ["_additional", "", [""]], ["_higher", "", [""]], ["_condition", 0, [0]], ["_dtg", [], [[]]], ["_direction", -1, [0]]];
_frame params ["", ["_planned", false, [false]], ["_hq", false, [false]]];
_echelon params [["_level", 0, [0]], ["_reinforced", false, [false]], ["_reduced", false, [false]]];
private _at = {[(_pos # 0) + (_this # 0) * _mpp, (_pos # 1) + (_this # 1) * _mpp]};
private _p = _px / 2;

// Modifier 1 above the icon, modifier 2 below it, inside the frame (letters
// until ICONS_TO_MAKE.md section 6 is made).
_parts params ["", ["_mod1", "", [""]], ["_mod2", "", [""]]];
if (_mod1 isNotEqualTo "") then {[_map, [0, _p * MOD_OFFSET_K] call _at, _mod1, _rgba, MOD_TEXT] call FUNC(drawText)};
if (_mod2 isNotEqualTo "") then {[_map, [0, -_p * MOD_OFFSET_K] call _at, _mod2, _rgba, MOD_TEXT] call FUNC(drawText)};

if (_level > 0) then {
    private _sign = (STRENGTHS) select ((parseNumber _reinforced) + 2 * (parseNumber _reduced));
    [_map, [0, _p + 8] call _at, format ["%1 %2", (ECHELON_MARKS) param [_level, ""], _sign], _rgba, AMP_TEXT] call FUNC(drawText);
};
[_map, [-_p - 4, 0] call _at, _designation, _rgba, AMP_TEXT, "left"] call FUNC(drawText);
if (_higher isNotEqualTo "" || _additional isNotEqualTo "") then {
    [_map, [_p + 4, -8] call _at, _higher, _rgba, AMP_TEXT, "right"] call FUNC(drawText);
    [_map, [_p + 4, 10] call _at, _additional, _rgba, AMP_TEXT, "right"] call FUNC(drawText);
};
[_map, [0, -_p - 18] call _at, _dtg param [0, ""], _rgba, AMP_TEXT] call FUNC(drawText);
private _bar = (CONDITION_COLOURS) param [_condition, []];
if (_bar isNotEqualTo []) then {
    _bar = +_bar;
    _bar set [3, _alpha];
    [_map, [[-_p, -_p - 4] call _at, [_p, -_p - 4] call _at], _bar, 4, false, false, _mpp] call FUNC(drawPath);
};
if (_hq) then {
    [_map, [[-_p, -_p] call _at, [-_p, -_p - 2.5 * _p] call _at], _rgba, 2, false, false, _mpp] call FUNC(drawPath);
};
if (_planned) then {
    [_map, [[-_p, -_p] call _at, [_p, -_p] call _at, [_p, _p] call _at, [-_p, _p] call _at], _rgba, 2, true, true, _mpp] call FUNC(drawPath);
};
if (_direction >= 0) then {
    private _from = [0, -_p] call _at;
    private _len = 2.5 * _px * _mpp;
    private _tip = [(_from # 0) + _len * sin _direction, (_from # 1) + _len * cos _direction];
    [_map, [_from, _tip], _rgba, 2, false, false, _mpp] call FUNC(drawPath);
    [_map, [_from, _tip], _rgba, 2, _mpp] call FUNC(drawArrowHead);
};
