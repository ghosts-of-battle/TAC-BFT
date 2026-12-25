#include "script_component.hpp"
/*
 * Author: YonV
 * Who may create, edit and delete C2 measures and set the board: the leader of
 * a group and a BFT admin. TAC-BFT has no
 * roles of its own (user, 2026-12-13:
 * "buttons did not work for me").
 *
 * Arguments:
 * 0: Unit <OBJECT>
 *
 * Return Value:
 * May edit <BOOL>
 *
 * Example:
 * [player] call tacbft_c2_fnc_canEdit
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]]];

if (isNull _unit) exitWith {false};
leader group _unit isEqualTo _unit
    || {([_unit] call EFUNC(bft,isAdmin)) isEqualTo true}
