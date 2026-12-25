#include "script_component.hpp"
/*
 * Author: YonV
 * Moves the open map to a point and lets go of you, so it stays there.
 *
 * Arguments:
 * 0: Position <ARRAY>
 *
 * Return Value:
 * Moved <BOOL>
 *
 * Example:
 * [_pos] call tacbft_flight_fnc_mapTo
 *
 * Public: Yes
 */

params [["_pos", [], [[]]]];

private _display = HOST_DISPLAY;
if (isNull _display || {count _pos < 2}) exitWith {false};
private _map = _display displayCtrl IDC_HOST_MAP;
if (isNull _map) exitWith {false};
if (HOST_DEVICE) then {[false] call EFUNC(devices,mfFollowSet)};
ctrlMapAnimClear _map;
_map ctrlMapAnimAdd [0, ctrlMapScale _map, _pos];
ctrlMapAnimCommit _map;
true
