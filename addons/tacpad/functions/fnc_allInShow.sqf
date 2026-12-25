#include "script_component.hpp"
/*
 * Author: YonV
 * ALL IN? on a passenger's keys, or taken down (FUNC(srvAllIn)). Two answers,
 * so it is a yes / no on F7 / F8 (FUNC(askKey)); the first answer anybody
 * aboard gives goes to the server and settles it for all. Taking it down also
 * takes down the same question from a support request's thread, so a requester
 * riding along is not left with it.
 *
 * Arguments:
 * 0: Show it - true, or false to take it down <BOOL>
 *
 * Return Value:
 * None
 *
 * Example:
 * [true] call tacbft_tacpad_fnc_allInShow
 *
 * Public: No
 */

params [["_show", false, [false]]];

if (!hasInterface) exitWith {};
if (isRemoteExecuted && {!([] call EFUNC(common,fromServer))}) exitWith {};

// Next frame: FUNC(askChoice) refuses a remote call, and this one is.
[{
    params ["_show"];
    if (_show) exitWith {
        [ALL_IN_ID, ALL_IN_TEXT, ALL_IN_WORDS, {
            params ["_index"];
            [call CBA_fnc_currentUnit, ALL_IN_ANSWERS select _index] remoteExecCall [QFUNC(srvAllIn), SERVER_OWNER];
        }, [], ALL_IN_WAIT] call FUNC(askChoice);
    };
    [ALL_IN_ID, "", []] call FUNC(askChoice);
    private _thread = (keys GVAR(asks)) select {((GVAR(asks) get _x) getOrDefault ["text", ""]) isEqualTo ALL_IN_TEXT};
    if (_thread isEqualTo []) exitWith {};
    {GVAR(asks) deleteAt _x} forEach _thread;
    [] call FUNC(askChanged);
}, [_show]] call CBA_fnc_execNextFrame;
