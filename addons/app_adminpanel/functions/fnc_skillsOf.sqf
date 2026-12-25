#include "script_component.hpp"
/*
 * Author: YonV
 * A man's skills as the game and ACE have them now (the SKILLS tab,
 * FUNC(tabSkills)): ACE's medic class and engineer level, EOD and the UAV
 * hacker trait. Without ACE the game's traits stand in: Medic is medic 1,
 * Engineer engineer 1, Explosive Specialist EOD.
 *
 * Arguments:
 * 0: The man <OBJECT>
 *
 * Return Value:
 * [medic 0-2, engineer 0-2, EOD, UAV] <ARRAY>
 *
 * Example:
 * [player] call tacbft_app_adminpanel_fnc_skillsOf
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]]];

if (isNull _unit) exitWith {[0, 0, false, false]};
[
    _unit getVariable ["ace_medical_medicClass", parseNumber (_unit getUnitTrait "Medic")],
    _unit getVariable ["ACE_IsEngineer", parseNumber (_unit getUnitTrait "Engineer")],
    _unit getVariable ["ACE_isEOD", _unit getUnitTrait "ExplosiveSpecialist"],
    _unit getUnitTrait "UAVHacker"
]
