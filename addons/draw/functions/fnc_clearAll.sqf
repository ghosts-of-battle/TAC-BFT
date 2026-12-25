#include "script_component.hpp"
/*
 * Author: YonV
 * SETTINGS > MARKS > DELETE EVERY MARK AND DRAWING, an admin's: the first press
 * arms it for CLEAR_ARM_S seconds, the second deletes everybody's saved items
 * (FUNC(srvClear)) and his own MY MAP ones. Drawings are kept per mission from one
 * play to the next, so this is how a mission is emptied of them. The mission's own
 * markers stay.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Deleted <BOOL>
 *
 * Example:
 * [] call tacbft_draw_fnc_clearAll
 *
 * Public: No
 */

if (diag_tickTime > GVAR(clearArmed)) exitWith {
    GVAR(clearArmed) = diag_tickTime + CLEAR_ARM_S;
    false
};
GVAR(clearArmed) = -1;
[player] remoteExecCall [QFUNC(srvClear), SERVER_OWNER];
{[_x] call FUNC(mineSave)} forEach keys GVAR(mine);
true
