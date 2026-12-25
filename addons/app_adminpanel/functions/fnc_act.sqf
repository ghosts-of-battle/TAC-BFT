#include "script_component.hpp"
/*
 * Author: YonV
 * Asks the server to do one admin action (FUNC(srvAct)), which checks the
 * sender is an admin before it does anything.
 *
 * Arguments:
 * 0: The action <STRING>
 * 1: Who or what it is done to <OBJECT> (optional, default objNull)
 * 2: Its arguments <ARRAY> (optional, default [])
 *
 * Return Value:
 * None
 *
 * Example:
 * ["heal", GVAR(target)] call tacbft_app_adminpanel_fnc_act
 *
 * Public: No
 */

params [["_verb", "", [""]], ["_target", objNull, [objNull]], ["_args", [], [[]]]];

[_verb, _target, _args] remoteExecCall [QFUNC(srvAct), SERVER_ID];
