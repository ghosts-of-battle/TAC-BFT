#include "script_component.hpp"
/*
 * Author: YonV
 * Moves the host's map to a place, at the scale it is at.
 *
 * Arguments:
 * 0: Position <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [getPos _unit] call tacbft_app_adminpanel_fnc_centre
 *
 * Public: No
 */

params [["_pos", [], [[]]]];

private _map = HOST_DISPLAY displayCtrl IDC_HOST_MAP;
if (isNull _map || {count _pos < 2}) exitWith {};
_map ctrlMapAnimAdd [0.3, ctrlMapScale _map, _pos];
ctrlMapAnimCommit _map;
