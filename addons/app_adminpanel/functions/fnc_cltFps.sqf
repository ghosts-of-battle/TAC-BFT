#include "script_component.hpp"
/*
 * Author: YonV
 * A player's FPS, for the FIND tab.
 *
 * Arguments:
 * 0: The player <OBJECT>
 * 1: His FPS <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [player, 58] remoteExecCall ["tacbft_app_adminpanel_fnc_cltFps", _admin]
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]], ["_fps", -1, [0]]];

if (isNull _unit) exitWith {};
GVAR(fps) set [getPlayerUID _unit, _fps];
