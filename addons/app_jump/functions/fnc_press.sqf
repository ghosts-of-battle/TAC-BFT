#include "script_component.hpp"
/*
 * Author: YonV
 * A press of the JUMP light, sent to the server (FUNC(srvLight)): RED with its
 * warning's seconds, or GREEN.
 *
 * Arguments:
 * 0: LIGHT_RED or LIGHT_GREEN <STRING>
 * 1: The warning's seconds, one of RED_SECONDS (RED only) <NUMBER> (optional, default 0)
 *
 * Return Value:
 * None
 *
 * Example:
 * ["green"] call tacbft_app_jump_fnc_press
 *
 * Public: No
 */

params [["_light", LIGHT_RED, [""]], ["_seconds", 0, [0]]];

[call CBA_fnc_currentUnit, _light, _seconds] remoteExecCall [QFUNC(srvLight), SERVER_OWNER];
