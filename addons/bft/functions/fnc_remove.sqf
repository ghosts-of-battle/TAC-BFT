#include "script_component.hpp"
/*
 * Author: Jacco Douma, TAC-BFT
 * Deletes every marker this machine drew last pass.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_bft_fnc_remove
 *
 * Public: No
 */

{
    deleteMarkerLocal _x;
} forEach GVAR(markers);

GVAR(markers) = [];
