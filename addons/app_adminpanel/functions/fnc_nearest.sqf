#include "script_component.hpp"
/*
 * Author: YonV
 * What the map marks that is nearest a press, on screen, if it is near
 * enough to mean it.
 *
 * Arguments:
 * 0: The map <CONTROL>
 * 1: The press [x, y] <ARRAY>
 *
 * Return Value:
 * The thing, or objNull <OBJECT>
 *
 * Example:
 * [_map, [_mx, _my]] call tacbft_app_adminpanel_fnc_nearest
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]], ["_at", [0, 0], [[]]]];

private _best = objNull;
private _bestD = PICK_NEAR;
{
    _x params ["_obj"];
    if (isNull _obj) then {continue};
    private _d = (_map ctrlMapWorldToScreen getPosVisual _obj) distance2D _at;
    if (_d < _bestD) then {
        _best = _obj;
        _bestD = _d;
    };
} forEach GVAR(drawList);
_best
