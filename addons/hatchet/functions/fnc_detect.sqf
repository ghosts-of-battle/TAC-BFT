#include "script_component.hpp"
/*
 * Author: YonV
 * Looks for Hatchet's H-60 under its new names, then its old ones (VERSIONS). The
 * bridge runs only when every function it calls is there; one that is missing is
 * named in the RPT.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Found <BOOL>
 *
 * Example:
 * [] call tacbft_hatchet_fnc_detect
 *
 * Public: No
 */

{
    _x params ["_prefix", "_base", "_inbox", "_selected"];
    if !(isClass (configFile >> "CfgVehicles" >> _base)) then {continue};
    private _missing = FN_NEEDED select {isNil (_prefix + _x)};
    if (_missing isNotEqualTo []) then {
        WARNING_2("Hatchet H-60 (%1) not linked - missing %2",_prefix,_missing);
        continue;
    };
    GVAR(prefix) = _prefix;
    GVAR(base) = _base;
    GVAR(inbox) = _inbox;
    GVAR(selected) = _selected;
    INFO_1("Hatchet H-60 (%1) linked",_prefix);
    break;
} forEach VERSIONS;
GVAR(prefix) isNotEqualTo ""
