#include "script_component.hpp"
/*
 * Author: YonV
 * Whether a measure is a squad's (TAC-BFT docs/DESIGN_C2_APP.md, Ownership):
 * its own, its platoon's (the ORBAT's platoon of that squad,
 * tacbft_players_fnc_platoonOf), or shared. A squad's HUD, warnings and board
 * triggers use only these; everyone on the side still sees every measure. A
 * plain drawing's owner is its audience.
 *
 * Arguments:
 * 0: Measure <HASHMAP>
 * 1: Squad name <STRING>
 *
 * Return Value:
 * The squad's <BOOL>
 *
 * Example:
 * [_measure, groupId group player] call tacbft_c2_fnc_owns
 *
 * Public: No
 */

params [["_measure", createHashMap, [createHashMap]], ["_squad", "", [""]]];

(_measure getOrDefault ["owner", [OWNER_SHARED, ""]]) params [["_kind", OWNER_SHARED, [""]], ["_name", "", [""]]];
switch (_kind) do {
    case OWNER_SQUAD: {(toUpper _name) isEqualTo toUpper _squad};
    case OWNER_PLATOON: {
        if (isNil QEFUNC(players,platoonOf)) exitWith {false};
        private _platoon = [_squad] call OPTFUNC(players,platoonOf);
        _platoon isNotEqualTo "" && {(toUpper _platoon) isEqualTo toUpper _name}
    };
    default {true};
}
