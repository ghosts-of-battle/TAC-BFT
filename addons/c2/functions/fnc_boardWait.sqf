#include "script_component.hpp"
/*
 * Author: YonV
 * After a change sent from the board: draws it again the moment the server's new
 * board is here (user, 2026-12-13: "this was slow to update made me think my entry
 * did nto take"). The app's own refresh waits for the pointer to leave the window,
 * which it has not when a button in it was just pressed. Watched for BOARD_WAIT
 * seconds; a menu or an override opened since is left alone.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_c2_fnc_boardWait
 *
 * Public: No
 */

[{
    private _raw = missionNamespace getVariable [format ["%1_%2", QGVAR(board), [side group player] call EFUNC(common,sideToText)], []];
    _raw isNotEqualTo (GVAR(boardSeen) # 0)
}, {
    if (GVAR(menu) isNotEqualTo [] || GVAR(overrideFor) isNotEqualTo "") exitWith {};
    if ((uiNamespace getVariable [QGVAR(tab), TAB_BOARD]) isNotEqualTo TAB_BOARD) exitWith {};
    if ([APP_ID] call EFUNC(tacpad,appAlive)) then {[APP_ID] call EFUNC(tacpad,openApp)};
}, [], BOARD_WAIT] call CBA_fnc_waitUntilAndExecute;
