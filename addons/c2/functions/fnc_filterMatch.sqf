#include "script_component.hpp"
/*
 * Author: YonV
 * Whether a measure passes a C2 filter (docs/new/DESIGN_OS.md O45, owner
 * 2026-12-06: ground platoon, ground squad, all ground, air, everyone). Set
 * on the LIST tab and carried to the small devices' C2 view (FUNC(pageView)).
 *
 *     ground platoon  a ground measure of the player's platoon, or of a squad
 *                     in it (tacbft_players_fnc_platoonOf)
 *     ground squad    a ground measure of the player's squad
 *     all ground      every ground measure
 *     air             every air measure: its type is on the airspace layer
 *     everyone        all of them
 *
 * Arguments:
 * 0: Measure <HASHMAP>
 * 1: Filter, one of FILTERS <STRING>
 *
 * Return Value:
 * Passes <BOOL>
 *
 * Example:
 * [_measure, "ground_squad"] call tacbft_c2_fnc_filterMatch
 *
 * Public: No
 */

params [["_measure", createHashMap, [createHashMap]], ["_filter", FILTER_EVERYONE, [""]]];

if (_filter isEqualTo FILTER_EVERYONE) exitWith {true};
private _type = _measure getOrDefault ["type", ""];
private _air = _type isNotEqualTo "" && {(([_type] call EFUNC(bft,measureType)) getOrDefault ["layer", LAYER_MEASURES]) isEqualTo LAYER_AIRSPACE};
if (_filter isEqualTo FILTER_AIR) exitWith {_air};
if (_air) exitWith {false};
if (_filter isEqualTo FILTER_GROUND) exitWith {true};

(_measure getOrDefault ["owner", [OWNER_SHARED, ""]]) params [["_kind", OWNER_SHARED, [""]], ["_name", "", [""]]];
private _squad = groupId group player;
if (_filter isEqualTo FILTER_SQUAD) exitWith {_kind isEqualTo OWNER_SQUAD && {(toUpper _name) isEqualTo toUpper _squad}};

// Ground platoon.
if (isNil QEFUNC(players,platoonOf)) exitWith {_kind isEqualTo OWNER_SQUAD && {(toUpper _name) isEqualTo toUpper _squad}};
private _platoon = toUpper ([_squad] call OPTFUNC(players,platoonOf));
if (_platoon isEqualTo "") exitWith {false};
switch (_kind) do {
    case OWNER_PLATOON: {(toUpper _name) isEqualTo _platoon};
    case OWNER_SQUAD: {(toUpper ([_name] call OPTFUNC(players,platoonOf))) isEqualTo _platoon};
    default {false};
}
