#include "script_component.hpp"
/*
 * Author: YonV
 * Whose position counts for a squad (TAC-BFT docs/DESIGN_C2_APP.md,
 * Reports): the group leader when he is alive and not unconscious, else the
 * first unit of the group that is. Unconscious is the engine's lifeState or
 * ACE's flag.
 *
 * Arguments:
 * 0: Group <GROUP>
 *
 * Return Value:
 * The reporter, objNull for none <OBJECT>
 *
 * Example:
 * [group player] call tacbft_c2_fnc_reporter
 *
 * Public: No
 */

params [["_group", grpNull, [grpNull]]];

if (isNull _group) exitWith {objNull};
private _fnc_up = {
    alive _this && {lifeState _this isNotEqualTo LIFE_DOWN} && {!(_this getVariable [ACE_UNCONSCIOUS, false])}
};
private _leader = leader _group;
if (_leader call _fnc_up) exitWith {_leader};
private _units = units _group;
_units param [_units findIf {_x call _fnc_up}, objNull]
