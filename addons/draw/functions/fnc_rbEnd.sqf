#include "script_component.hpp"
/*
 * Author: YonV
 * One end of a range and bearing line (step 7) from a press on the map: the
 * unit of the track pressed, when it has one, else the point.
 *
 * Arguments:
 * 0: The map <CONTROL>
 * 1: The press, in screen coordinates <ARRAY>
 *
 * Return Value:
 * End: a unit <OBJECT> or a point [x, y] <ARRAY>
 *
 * Example:
 * [_map, [_mx, _my]] call tacbft_draw_fnc_rbEnd
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]], ["_screen", [0, 0], [[]], 2]];

private _hit = [_map, _screen] call EFUNC(bft,hitTest);
private _unit = _hit param [2, objNull];
if (_unit isEqualType objNull && {!isNull _unit}) exitWith {_unit};
private _at = _map ctrlMapScreenToWorld _screen;
[_at # 0, _at # 1]
