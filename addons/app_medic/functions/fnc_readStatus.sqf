#include "script_component.hpp"
/*
 * Author: YonV
 * The patient page's status lines: blood type, blood volume, bleeding, pain,
 * airway, chest and cardiac rhythm, and under KAT core temperature.
 *
 * Blood, bleeding and pain are ACE's, the same under all three systems (KAT's
 * blood volume is its own for a local man - FUNC(bloodVolume)). Airway, chest
 * and rhythm are KAT's or ACM's (FUNC(readAirway), FUNC(readChest),
 * FUNC(readRhythm)); under ACE alone they say NOT IN ACE MEDICAL rather than
 * claiming CLEAR.
 *
 * ACE's pain level is local to the patient's machine; a remote patient's PAIN
 * line shows ACE's published in-pain flag instead.
 *
 * Arguments:
 * 0: Unit <OBJECT>
 * 1: Bleed grade from FUNC(patientState), -1 none <NUMBER>
 *
 * Return Value:
 * One entry per line: [label, value, note, hot] <ARRAY>
 *
 * Example:
 * [_unit, 2] call tacbft_app_medic_fnc_readStatus
 *
 * Public: No
 */

params [["_unit", objNull, [objNull]], ["_grade", -1, [0]]];

private _rows = [];

// --- blood ------------------------------------------------------------------------
_rows pushBack ["BLOOD TYPE", [_unit] call FUNC(bloodType), "DOG TAGS", false];

private _volume = [_unit] call FUNC(bloodVolume);
private _class = _unit getVariable [ACEV_HEMORRHAGE, 0];
_rows pushBack [
    "BLOOD VOLUME",
    format ["%1 L", (_volume max 0) toFixed 1],
    ["", format ["CLASS %1 HEMORRHAGE", _class]] select (_class > 0),
    _class >= HEMORRHAGE_HOT
];

_rows pushBack ["BLEEDING", if (_grade < 0) then {"NONE"} else {BLEED_WORDS select _grade}, "", _grade >= BLEED_HEAVY];

if (local _unit) then {
    private _pain = _unit getVariable [ACEV_PAIN, 0];
    private _painStep = PAIN_STEPS findIf {_pain < _x};
    if (_painStep < 0) then {_painStep = count PAIN_STEPS};
    _rows pushBack ["PAIN", PAIN_WORDS select _painStep, "", _painStep >= (count PAIN_STEPS)];
} else {
    private _inPain = (_unit getVariable [ACEV_IN_PAIN, false]) isEqualTo true;
    _rows pushBack ["PAIN", PAIN_REMOTE_WORDS select _inPain, "LEVEL LOCAL ONLY", false];
};

// --- the system's own ------------------------------------------------------------
_rows pushBack ([_unit] call FUNC(readAirway));
_rows pushBack ([_unit] call FUNC(readChest));

([_unit] call FUNC(readRhythm)) params ["_rhythm", "_source"];
_rows pushBack [
    "RHYTHM",
    ["--", RHYTHMS select (_rhythm max 0)] select (_rhythm > -1),
    _source,
    _rhythm > RHYTHM_SINUS
];

if (GVAR(system) isEqualTo SYS_KAT) then {
    private _temp = _unit getVariable [KATV_TEMPERATURE, -1];
    if !(_temp isEqualType 0) then {_temp = -1};
    if (_temp > 0) then {
        _rows pushBack ["TEMP", format ["%1 C", _temp toFixed 1], ["", "HYPOTHERMIC"] select (_temp < KAT_TEMP_COLD), _temp < KAT_TEMP_COLD];
    };
};

_rows
