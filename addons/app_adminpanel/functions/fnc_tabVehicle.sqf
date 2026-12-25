#include "script_component.hpp"
/*
 * Author: YonV
 * VEHICLE: what he is in and as what, its damage and fuel, and REPAIR,
 * REFUEL, REARM, UNSTUCK (a free place near, set upright) and DISMOUNT. On
 * foot, UNSTUCK only.
 *
 * Arguments:
 * 0: The tab's body <CONTROL>
 * 1: Width <NUMBER>
 * 2: Row height <NUMBER>
 * 3: What was picked <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_body, _w, _rowH, _target] call tacbft_app_adminpanel_fnc_tabVehicle
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_w", 0, [0]], ["_rowH", 0, [0]], ["_target", objNull, [objNull]]];

private _veh = vehicle _target;
private _top = 0;
if (_veh isEqualTo _target && {_target isKindOf "CAManBase"}) exitWith {
    _top = [_body, _top, _w, _rowH, "IN", "ON FOOT"] call FUNC(row);
    [_body, _top + PAD * HOST_H, _w, _rowH, [
        ["UNSTUCK", {params ["_t"]; ["unstuck", _t] call FUNC(act)}, [_target]]
    ]] call FUNC(buttons);
};

private _role = "";
if (_target isKindOf "CAManBase") then {
    _role = format [" · %1", toUpper ((assignedVehicleRole _target) param [0, ""])];
};
_top = [_body, _top, _w, _rowH, "IN", format ["%1%2", toUpper getText (configOf _veh >> "displayName"), _role]] call FUNC(row);
_top = [_body, _top, _w, _rowH, "DAMAGE · FUEL", format ["%1%3 · %2%3", round (damage _veh * 100), round (fuel _veh * 100), "%"]] call FUNC(row);
_top = _top + PAD * HOST_H;
_top = [_body, _top, _w, _rowH, [
    ["REPAIR", {params ["_v"]; ["repair", _v] call FUNC(act)}, [_veh]],
    ["REFUEL", {params ["_v"]; ["refuel", _v] call FUNC(act)}, [_veh]],
    ["REARM", {params ["_v"]; ["rearm", _v] call FUNC(act)}, [_veh]]
]] call FUNC(buttons);
[_body, _top, _w, _rowH, [
    ["UNSTUCK", {params ["_v"]; ["unstuck", _v] call FUNC(act)}, [_veh]],
    ["DISMOUNT", {params ["_v"]; ["dismount", _v] call FUNC(act)}, [_veh]]
]] call FUNC(buttons);
