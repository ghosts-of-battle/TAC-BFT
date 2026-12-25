#include "script_component.hpp"
/*
 * Author: YonV
 * The unit type and side of a marker class: FUNC(unitIcon) the other way.
 *
 * Arguments:
 * 0: CfgMarkers class <STRING>
 *
 * Return Value:
 * [unit type, side's colour id], [] for a class that is no unit <ARRAY>
 *
 * Example:
 * ["o_armor"] call tacbft_draw_fnc_unitOf
 *
 * Public: No
 */

params [["_class", "", [""]]];

private _lower = toLowerANSI _class;
private _at = SIDES findIf {_lower find (_x # 2) isEqualTo 0};
if (_at < 0) exitWith {[]};
(SIDES # _at) params ["_side", "", "_prefix"];
private _type = _lower select [count _prefix];
if ((UNIT_TYPES findIf {(_x # 0) isEqualTo _type}) < 0) exitWith {[]};
[_type, _side]
