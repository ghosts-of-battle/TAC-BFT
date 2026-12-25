#include "script_component.hpp"
/*
 * Author: YonV
 * A crewman asks his passengers ALL IN? (FUNC(allInRadial), or ALL IN? from a
 * support request's crew questions - FUNC(askKey)). The server puts it on
 * every passenger's keys (FUNC(srvAllIn)).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_tacpad_fnc_allInAsk
 *
 * Public: No
 */

if (!hasInterface) exitWith {};
[call CBA_fnc_currentUnit, ""] remoteExecCall [QFUNC(srvAllIn), SERVER_OWNER];
