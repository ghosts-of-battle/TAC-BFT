#include "script_component.hpp"
/*
 * Author: YonV
 * Which medical system is loaded: ACM, KAT or ACE medical alone (user,
 * 2026-12-08: "it will only be one of the 3"). KAT and ACM both run on top of
 * ACE medical, so ACE is checked last. Should two of them be loaded at once,
 * the first found wins and the RPT says so.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * SYS_ACM, SYS_KAT, SYS_ACE or SYS_NONE <STRING>
 *
 * Example:
 * [] call tacbft_app_medic_fnc_system
 *
 * Public: No
 */

private _found = [[ACM_PATCH, SYS_ACM], [KAT_PATCH, SYS_KAT], [ACE_PATCH, SYS_ACE]] select {
    isClass (configFile >> "CfgPatches" >> (_x # 0))
} apply {_x # 1};

if (SYS_ACM in _found && {SYS_KAT in _found}) then {
    WARNING("ACM and KAT are both loaded - the MEDIC app reads ACM");
};

_found param [0, SYS_NONE]
