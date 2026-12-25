#include "script_component.hpp"
/*
 * Author: YonV
 * Opens a tasking's thread in TAC//MSG.
 *
 * Arguments:
 * 0: Thread id <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["T0007"] call tacbft_app_task_fnc_openThread
 *
 * Public: No
 */

params [["_thread", "", [""]]];
if (_thread isEqualTo "") exitWith {};

// Deferred: the button this came from goes when the reader opens.
[{
    params ["_id"];
    if (isNull (uiNamespace getVariable [QEGVAR(tacpad,reader), displayNull])) then {[false] call EFUNC(tacpad,openReader)};
    EGVAR(tacpad,composeOn) = false;
    EGVAR(tacpad,readerThread) = _id;
    [_id, {{[] call EFUNC(tacpad,readerDraw)} call CBA_fnc_execNextFrame}] call EFUNC(messaging,open);
    [] call EFUNC(tacpad,readerDraw);
}, [_thread]] call CBA_fnc_execNextFrame;
