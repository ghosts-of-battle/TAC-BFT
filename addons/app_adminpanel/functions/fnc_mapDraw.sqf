#include "script_component.hpp"
/*
 * Author: YonV
 * The map's marks while the panel is open: the left tab's things, and the one
 * picked, larger and in the accent colour.
 *
 * Arguments:
 * 0: The map <CONTROL>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_map] call tacbft_app_adminpanel_fnc_mapDraw
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]]];

if ((uiNamespace getVariable [QEGVAR(tacpad,appCurrent), ""]) isNotEqualTo APP_ID) exitWith {};

private _ink = ["ink"] call EFUNC(tacpad,theme);
private _dim = ["dim"] call EFUNC(tacpad,theme);
{
    _x params ["_obj", "_label"];
    if (isNull _obj) then {continue};
    _map drawIcon [MAP_DOT, [_dim, _ink] select (_label isNotEqualTo ""), getPosVisual _obj, MAP_DOT_PX, MAP_DOT_PX, 0, _label, 1, MAP_TEXT, MAP_FONT, "right"];
} forEach GVAR(drawList);

if (!isNull GVAR(target)) then {
    _map drawIcon [MAP_DOT, ["accent"] call EFUNC(tacpad,theme), getPosVisual GVAR(target), MAP_DOT_ON_PX, MAP_DOT_ON_PX, 0, toUpper name GVAR(target), 1, MAP_TEXT, MAP_FONT, "right"];
};
