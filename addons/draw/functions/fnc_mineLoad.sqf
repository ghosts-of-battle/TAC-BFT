#include "script_component.hpp"
/*
 * Author: YonV
 * MY MAP: loads this player's own items for this mission (FUNC(mineSave)).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Items loaded <NUMBER>
 *
 * Example:
 * [] call tacbft_draw_fnc_mineLoad
 *
 * Public: No
 */

GVAR(mine) = createHashMap;
{
    private _item = createHashMapFromArray _x;
    if ((_item getOrDefault ["id", ""]) isNotEqualTo "") then {
        _item set ["side", side group player];
        GVAR(mine) set [_item get "id", _item];
    };
} forEach ((profileNamespace getVariable [[STORE_KEY_MINE] call FUNC(missionKey), []]) select {_x isEqualType []});
GVAR(mineSerial) = GVAR(mineSerial) + 1;
count GVAR(mine)
