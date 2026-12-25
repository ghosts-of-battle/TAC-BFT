#include "script_component.hpp"
/*
 * Author: YonV
 * Whether a unit is on a layer by one of its rules (FUNC(channels)). TAC-BFT
 * has no roles (user, 2026-12-20: "there is no role set up in bft"), so a
 * layer goes by squad and side only:
 *
 *     all            everyone on the side
 *     own_squad      the item's squad (reading); anyone (placing)
 *     own_platoon    the item's platoon (reading; the side with no platoon
 *                    source); anyone (placing)
 *     squad:<NAME>   the unit's squad is that one
 *
 * Any other rule fits nobody.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Rule <STRING>
 * 2: The item's squad, "" when placing <STRING> (optional, default "")
 *
 * Return Value:
 * Fits <BOOL>
 *
 * Example:
 * [player, "own_squad"] call tacbft_draw_fnc_ruleMatch
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]], ["_rule", "", [""]], ["_squad", "", [""]]];

if (isNull _unit) exitWith {false};
private _own = groupId group _unit;
(_rule splitString ":") params [["_head", ""], ["_arg", ""]];
switch (toLowerANSI _head) do {
    case "all": {true};
    case "own_squad": {_squad isEqualTo "" || {(toUpper _squad) isEqualTo toUpper _own}};
    case "own_platoon": {
        if (_squad isEqualTo "") exitWith {true};
        // No platoon source loaded (TAC-BFT alone has none): the side is one platoon.
        if (isNil QEFUNC(players,platoonOf)) exitWith {true};
        private _theirs = [_squad] call OPTFUNC(players,platoonOf);
        _theirs isNotEqualTo "" && {_theirs isEqualTo ([_own] call OPTFUNC(players,platoonOf))}
    };
    case "squad": {(toUpper _own) isEqualTo toUpper _arg};
    default {false};
}
