#include "script_component.hpp"
/*
 * Author: YonV
 * A man's blood type, off his tags. Always shown - it is stamped on him, not
 * measured.
 *
 * ACM keeps it as a number (ACM_circulation_BloodType, -1 until rolled), KAT
 * as a string ("A", "A_N" for Rh negative - kat_circulation_bloodtype), both
 * published. Failing those, ACE's dog tag data (ace_dogtags_dogtagData, its
 * third field), then ACE's getDogtagData, then TAC-BFT's own dealt type
 * (tacbft_common_fnc_bloodType) so a mission without dog tags still has one.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 *
 * Return Value:
 * Blood type, "UNKNOWN" when there is nothing to read <STRING>
 *
 * Example:
 * [_unit] call tacbft_app_medic_fnc_bloodType
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]]];

if (isNull _unit) exitWith {"UNKNOWN"};

private _own = "";
switch (GVAR(system)) do {
    case SYS_ACM: {
        private _acm = _unit getVariable [ACMV_BLOOD_TYPE, -1];
        if !(_acm isEqualType 0) then {_acm = -1};
        if (_acm >= 0 && _acm < count BLOOD_TYPES) then {_own = BLOOD_TYPES select _acm};
    };
    case SYS_KAT: {
        private _kat = _unit getVariable [KATV_BLOOD_TYPE, ""];
        private _i = KAT_BLOOD_TYPES findIf {(_x # 0) isEqualTo _kat};
        if (_i > -1) then {_own = (KAT_BLOOD_TYPES # _i) # 1};
    };
};
if (_own isNotEqualTo "") exitWith {_own};

private _tags = _unit getVariable [ACEV_DOGTAG_DATA, []];
if (_tags isEqualTo [] && {!isNil "ace_dogtags_fnc_getDogtagData"}) then {
    _tags = [_unit] call ace_dogtags_fnc_getDogtagData;
};
private _type = if (_tags isEqualType []) then {_tags param [2, ""]} else {""};
if (_type isEqualType "" && _type isNotEqualTo "") exitWith {_type};

private _dealt = [_unit] call EFUNC(common,bloodType);
["UNKNOWN", _dealt] select (_dealt isNotEqualTo "")
