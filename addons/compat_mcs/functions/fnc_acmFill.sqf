#include "script_component.hpp"
/*
 * Author: YonV
 * Server: ACM on the MCS medical container's shelves. The mcs_acm patch adds
 * "ACE + ACM" (value ACM_SUPPLY_VALUE) to the container's Eden attribute
 * "Medical Supplies" when ACM is loaded. MCS fills that value as its standard
 * set (mcs_fnc_medFill: the ACE advanced crate in front, the ACE crate at the
 * rear); once both shelves exist (mcs_medShelves) this adds, once per
 * container, the contents of ACM's own crates from their config -
 *
 *   front shelf  ACM_MedicalSupplyCrate_Advanced
 *   rear shelf   ACM_MedicalSupplyCrate_Basic, ACM_CBRN_SupplyCrate
 *
 * Read from the crates, so it follows ACM when ACM changes its items.
 *
 * The treatment side needs nothing: MCS already marks the container an ACE
 * medical facility while it stands expanded (ace_medical_isMedicalFacility),
 * and ACM asks ACE's isInMedicalFacility.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_compat_mcs_fnc_acmFill
 *
 * Public: No
 */

if (!isServer || {!isClass (configFile >> "CfgPatches" >> "ACM_core")}) exitWith {};

private _fnc_add = {
    params ["_box", "_crate"];
    private _cfg = configFile >> "CfgVehicles" >> _crate;
    if (!isClass _cfg) exitWith {};
    {
        _x params ["_section", "_key", "_kind"];
        {
            private _name = getText (_x >> _key);
            private _count = getNumber (_x >> "count");
            if (_name isEqualTo "" || _count <= 0) then {continue};
            switch (_kind) do {
                case "item": {_box addItemCargoGlobal [_name, _count]};
                case "magazine": {_box addMagazineCargoGlobal [_name, _count]};
                case "weapon": {_box addWeaponCargoGlobal [_name, _count]};
                case "backpack": {_box addBackpackCargoGlobal [_name, _count]};
            };
        } forEach ("true" configClasses (_cfg >> _section));
    } forEach [
        ["TransportItems", "name", "item"],
        ["TransportMagazines", "magazine", "magazine"],
        ["TransportWeapons", "weapon", "weapon"],
        ["TransportBackpacks", "backpack", "backpack"]
    ];
};

{
    private _c = _x;
    if (isNull _c || {_c getVariable [QGVAR(acmDone), false]}) then {continue};
    if ((_c getVariable ["mcs_attrSupply", 0]) isNotEqualTo ACM_SUPPLY_VALUE) then {continue};
    private _shelves = (_c getVariable ["mcs_medShelves", []]) select {!isNull _x};
    if (count _shelves < 2) then {continue};

    _c setVariable [QGVAR(acmDone), true];
    {[_shelves select 0, _x] call _fnc_add} forEach ACM_FRONT_CRATES;
    {[_shelves select 1, _x] call _fnc_add} forEach ACM_REAR_CRATES;
    INFO_1("ACM supplies on MCS medical container %1",_c);
} forEach (missionNamespace getVariable ["mcs_meds", []]);
