#include "script_component.hpp"
/*
 * Author: YonV
 * A man's cardiac rhythm, as an index into RHYTHMS, and where it was read.
 * The tablet is an EKG (user, 2026-10-22), so the rhythm is live on every man
 * the system has set up.
 *
 * ACM: ACM_circulation_Cardiac_RhythmState, its own enum (RHYTHMS is ACM's
 * order); AED pads named as the source when on. KAT: the cardiac arrest type
 * (kat_circulation_cardiacArrestType, 0 none) mapped through KAT_RHYTHMS.
 * ACE alone has only arrest or not: ASYSTOLE is not claimed, so it answers -1.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 *
 * Return Value:
 * 0: Index into RHYTHMS, -1 when not known <NUMBER>
 * 1: Source <STRING>
 *
 * Example:
 * ([_unit] call tacbft_app_medic_fnc_readRhythm) params ["_rhythm", "_source"]
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]]];

switch (GVAR(system)) do {
    case SYS_ACM: {
        private _pads = (_unit getVariable [ACMV_AED_PADS, false]) isEqualTo true;
        private _r = _unit getVariable ACMV_RHYTHM;
        if (isNil "_r") exitWith {[-1, "NOT MONITORED"]};
        if !(_r isEqualType 0) then {_r = -1};
        if (_r < 0 || _r >= count RHYTHMS) exitWith {[-1, "UNKNOWN"]};
        [_r, ["TABLET EKG - LIVE", "AED PADS - LIVE"] select _pads]
    };
    case SYS_KAT: {
        private _type = _unit getVariable [KATV_ARREST_TYPE, 0];
        if !(_type isEqualType 0) then {_type = -1};
        if (_type < 0 || _type >= count KAT_RHYTHMS) exitWith {[-1, "UNKNOWN"]};
        [KAT_RHYTHMS select _type, "TABLET EKG - LIVE"]
    };
    default {[-1, NOTE_NOT_MODELLED]};
}
