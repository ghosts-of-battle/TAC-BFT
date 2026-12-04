#include "script_component.hpp"
/* ----------------------------------------------------------------------------
Function: tacbft_common_fnc_sortGroupsBySide

Description:
    Filters a list of groups down to one side.

Parameters:
    _groups : ARRAY of GROUP
    _side   : SIDE

Returns:
    ARRAY of GROUP

Example:
    [allGroups, side player] call tacbft_common_fnc_sortGroupsBySide;

Author:
    Mr H. (original, MRHMilsimTools, ADPL-SA), ported by TAC-BFT
---------------------------------------------------------------------------- */
params [["_groups", [], [[]]], "_side"];

_groups select {side _x isEqualTo _side}
