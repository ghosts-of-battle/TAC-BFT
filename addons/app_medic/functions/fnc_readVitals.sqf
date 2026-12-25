#include "script_component.hpp"
/*
 * Author: YonV
 * The four numbers a medic monitors - heart rate, blood pressure, SpO2 and
 * respiration rate - each as what is on the screen and where it came from.
 *
 * THE TABLET IS AN EKG, A PULSE OXIMETER AND A NIBP (user, 2026-10-22 and
 * 2026-10-24), so heart rate, blood pressure and SpO2 are live on every man
 * the medical system has set up, and respiration where the system keeps it
 * (KAT, ACM). A device placed on the patient is named as the source and wins:
 *
 *   ACM   pulse oximeter on an arm (HR, SpO2), pressure cuff (BP), the AED's
 *         pulse oximeter lead, NIBP cuff and capnograph (SpO2, BP, RR)
 *   KAT   pulse oximeter (HR, SpO2), the AED X vitals monitor (all four);
 *         SpO2 off the blood gas, RR off kat_breathing_breathRate
 *   ACE   the tablet's own leads; no respiration
 *
 * Otherwise the last reading a medic took by hand (FUNC(recordCheck)) with its
 * age and who took it; with neither, "--" and NOT MONITORED. A dead man's
 * lines are all "--" and DEAD.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 *
 * Return Value:
 * Four entries, HR / BP / SpO2 / RR, each [label, value, unit, source, live] <ARRAY>
 *
 * Example:
 * [_unit] call tacbft_app_medic_fnc_readVitals
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]]];

private _system = GVAR(system);
private _acm = _system isEqualTo SYS_ACM;
private _kat = _system isEqualTo SYS_KAT;
private _alive = alive _unit;

// The devices on the patient. ACM's arrays are the two arms, left then right.
private _oxArm = -1;
private _cuffArm = -1;
private _aedOx = -1;
private _aedCuff = -1;
private _capno = false;
private _oxShown = [0, 0];
private _katOx = false;
private _katMonitor = false;
if (_acm && _alive) then {
    private _placed = _unit getVariable [ACMV_PULSEOX, [false, false]];
    private _shown = _unit getVariable [ACMV_PULSEOX_DISPLAY, [[0, 0], [0, 0]]];
    _oxArm = [0, 1] findIf {
        (_placed param [_x, false]) isEqualTo true && {((_shown param [_x, [0, 0]]) param [1, 0]) > 0}
    };
    if (_oxArm < 0) then {_oxArm = _placed find true};
    _oxShown = _shown param [_oxArm max 0, [0, 0]];
    _cuffArm = (_unit getVariable [ACMV_CUFF, [false, false]]) find true;
    _aedOx = _unit getVariable [ACMV_AED_PULSEOX, -1];
    _aedCuff = _unit getVariable [ACMV_AED_CUFF, -1];
    _capno = (_unit getVariable [ACMV_AED_CAPNO, false]) isEqualTo true;
};
if (_kat && _alive) then {
    // Its type is not checked: a flag, or a per-arm list of flags.
    private _ox = _unit getVariable [KATV_PULSEOX, false];
    _katOx = _ox isEqualTo true || {_ox isEqualType [] && {true in _ox}};
    _katMonitor = (_unit getVariable [KATV_MONITOR, false]) isEqualTo true;
};

// The last hand reading of a kind - or "--" when nobody has taken one.
private _fnc_manual = {
    params ["_slot", "_format"];
    private _rec = _unit getVariable [CHECK_VARS select _slot, []];
    if (_rec isEqualTo []) exitWith {["--", "NOT MONITORED", false]};
    _rec params ["_value", "_at", ["_by", ""]];
    [
        [_value] call _format,
        format ["BY HAND %1 AGO%2", [_at] call FUNC(age), ["", " - " + toUpper _by] select (_by isNotEqualTo "")],
        false
    ]
};
private _fnc_number = {
    params ["_v"];
    str round _v
};
// ACE keeps blood pressure as [diastolic, systolic]; ACM's AED NIBP display
// is the other way round, [systolic, diastolic].
private _fnc_pressure = {
    params ["_v"];
    _v params [["_low", 0], ["_high", 0]];
    format ["%1/%2", round _high, round _low]
};
private _fnc_nibp = {
    params ["_v"];
    _v params [["_sys", 0], ["_dia", 0]];
    format ["%1/%2", round _sys, round _dia]
};
private _hasHr = _alive && {!isNil {_unit getVariable ACEV_HEART_RATE}};
private _hasBp = _alive && {!isNil {_unit getVariable ACEV_BLOOD_PRESSURE}};

// --- heart rate -----------------------------------------------------------------
private _hr = switch (true) do {
    case (_oxArm > -1): {
        private _pr = round (_oxShown param [1, 0]);
        [[str _pr, "PULSE OX - LIVE", true], ["--", "PULSE OX - NO SIGNAL", false]] select (_pr isEqualTo 0)
    };
    case (_hasHr): {
        private _source = switch (true) do {
            case (_katMonitor): {"AED X - LIVE"};
            case (_katOx): {"PULSE OX - LIVE"};
            default {"TABLET EKG - LIVE"};
        };
        [str round (_unit getVariable [ACEV_HEART_RATE, 0]), _source, true]
    };
    default {[0, _fnc_number] call _fnc_manual};
};

// --- blood pressure ---------------------------------------------------------------
private _bp = switch (true) do {
    case (_cuffArm > -1): {
        [[_unit getVariable [ACEV_BLOOD_PRESSURE, [0, 0]]] call _fnc_pressure, "CUFF - LIVE", true]
    };
    case (_aedCuff > -1): {
        private _nibp = _unit getVariable [ACMV_AED_NIBP, [0, 0]];
        [[[_nibp] call _fnc_nibp, "AED NIBP - LIVE", true], ["--", "AED NIBP - CYCLING", false]] select ((_nibp param [0, 0]) isEqualTo 0)
    };
    case (_hasBp): {
        [[_unit getVariable [ACEV_BLOOD_PRESSURE, [0, 0]]] call _fnc_pressure, ["TABLET NIBP - LIVE", "AED X - LIVE"] select _katMonitor, true]
    };
    default {[1, _fnc_pressure] call _fnc_manual};
};

// --- SpO2 -----------------------------------------------------------------------
private _spo2 = switch (true) do {
    case (_oxArm > -1): {
        private _sat = round (_oxShown param [0, 0]);
        [[str _sat, "PULSE OX - LIVE", true], ["--", "PULSE OX - NO SIGNAL", false]] select (_sat isEqualTo 0)
    };
    case (_aedOx > -1): {
        private _sat = round (_unit getVariable [ACMV_AED_SPO2, 0]);
        [[str _sat, "AED - LIVE", true], ["--", "AED - NO SIGNAL", false]] select (_sat <= 0)
    };
    default {
        private _sat = if (_alive) then {[_unit] call FUNC(spo2)} else {-1};
        if (_sat < 0) then {
            ["--", "NOT MONITORED", false]
        } else {
            private _source = switch (true) do {
                case (_katMonitor): {"AED X - LIVE"};
                case (_katOx): {"PULSE OX - LIVE"};
                default {"TABLET PULSE OX - LIVE"};
            };
            [str round _sat, _source, true]
        }
    };
};

// --- respiration rate --------------------------------------------------------------
private _rr = switch (true) do {
    case (_capno): {
        private _rate = round (_unit getVariable [ACMV_AED_RR, 0]);
        [[str _rate, "CAPNOGRAPH - LIVE", true], ["--", "CAPNOGRAPH - NO SIGNAL", false]] select (_rate isEqualTo 0)
    };
    default {
        private _rate = if (_alive) then {[_unit] call FUNC(respRate)} else {-1};
        switch (true) do {
            case (_rate >= 0): {[str round _rate, ["TABLET RESP - LIVE", "AED X - LIVE"] select _katMonitor, true]};
            case (_system isEqualTo SYS_ACE && {(_unit getVariable [CHECK_VARS select 2, []]) isEqualTo []}): {["--", NOTE_NOT_MODELLED, false]};
            default {[2, _fnc_number] call _fnc_manual};
        }
    };
};

if (!_alive) then {
    {
        _x set [0, "--"];
        _x set [1, "DEAD"];
        _x set [2, false];
    } forEach [_hr, _bp, _spo2, _rr];
};

[
    ["HEART RATE", _hr # 0, "BPM", _hr # 1, _hr # 2],
    ["BLOOD PRESSURE", _bp # 0, "MMHG", _bp # 1, _bp # 2],
    ["SPO2", _spo2 # 0, "%", _spo2 # 1, _spo2 # 2],
    ["RESP RATE", _rr # 0, "/MIN", _rr # 1, _rr # 2]
]
