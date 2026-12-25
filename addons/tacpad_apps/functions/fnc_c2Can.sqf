#include "script_component.hpp"
/*
 * Author: YonV
 * Whether this man gets the C2 DRAW cells (FUNC(c2Cells)): the C2 addon is
 * loaded with its draw actions, and it says he may make measures.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * May draw C2 measures <BOOL>
 *
 * Example:
 * [] call tacbft_tacpad_apps_fnc_c2Can
 *
 * Public: No
 */

(missionNamespace getVariable [QEGVAR(c2,on), false]) && {!isNil QEFUNC(c2,drawAction)} && {!isNil QEFUNC(c2,canEdit)} && {([player] call OPTFUNC(c2,canEdit)) isEqualTo true}
