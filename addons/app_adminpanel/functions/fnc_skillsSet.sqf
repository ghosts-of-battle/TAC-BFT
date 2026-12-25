#include "script_component.hpp"
/*
 * Author: YonV
 * Gives a man his skills for this mission (the SKILLS tab; user, 2026-12-22:
 * "a way in TAC BFT to give people skills for that mission"): ACE's medic
 * class, engineer level and EOD, and the game's Medic, Engineer, Explosive
 * Specialist and UAV Hacker traits. Run where the man is local. For the
 * player himself they are kept on this machine and given again to each new
 * body after a respawn (XEH_postInit); they go with the mission.
 *
 * Arguments:
 * 0: The man <OBJECT>
 * 1: [medic 0-2, engineer 0-2, EOD, UAV] <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [player, [1, 0, false, false]] call tacbft_app_adminpanel_fnc_skillsSet
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]], ["_skills", [], [[]]]];

if (isNull _unit || {!local _unit}) exitWith {};
_skills params [["_medic", 0, [0]], ["_engineer", 0, [0]], ["_eod", false, [false]], ["_uav", false, [false]]];

_unit setVariable ["ace_medical_medicClass", _medic, true];
_unit setVariable ["ACE_IsEngineer", _engineer, true];
_unit setVariable ["ACE_isEOD", _eod, true];
_unit setUnitTrait ["Medic", _medic > 0];
_unit setUnitTrait ["Engineer", _engineer > 0];
_unit setUnitTrait ["ExplosiveSpecialist", _eod];
_unit setUnitTrait ["UAVHacker", _uav];

if (_unit isEqualTo player) then {GVAR(mySkills) = +_skills};
