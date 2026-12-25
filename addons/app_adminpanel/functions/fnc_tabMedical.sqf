#include "script_component.hpp"
/*
 * Author: YonV
 * MEDICAL: his state and, with ACE, his heart rate, blood pressure, blood,
 * SpO2 and pain as ACE last sent them; then STABILIZE (ACE: stops the
 * bleeding), WAKE UP and HEAL FULL.
 *
 * Arguments:
 * 0: The tab's body <CONTROL>
 * 1: Width <NUMBER>
 * 2: Row height <NUMBER>
 * 3: The man <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_body, _w, _rowH, _man] call tacbft_app_adminpanel_fnc_tabMedical
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_w", 0, [0]], ["_rowH", 0, [0]], ["_man", objNull, [objNull]]];

if (isNull _man) exitWith {
    [_body, [0, 0, _w, _rowH], "NO ONE IN IT.", ["dim"] call EFUNC(tacpad,theme), TEXT_BODY] call EFUNC(tacpad,drawText);
};

private _ace = ACE_MEDICAL;
private _top = 0;
private _out = _man getVariable ["ACE_isUnconscious", false] || {lifeState _man isEqualTo "INCAPACITATED"};
private _bleeding = (_man getVariable ["ace_medical_woundBleeding", 0]) > 0;
private _state = switch (true) do {
    case (!alive _man): {["DEAD", RGBA_BAD]};
    case (_out): {["UNCONSCIOUS", RGBA_BAD]};
    case (_bleeding): {["BLEEDING", RGBA_BAD]};
    default {["OK · NOT BLEEDING", RGBA_GOOD]};
};
_top = [_body, _top, _w, _rowH, "STATUS", _state # 0, _state # 1] call FUNC(row);

private _fnc_read = {
    params ["_var", "_fmt"];
    private _value = _man getVariable _var;
    if (isNil "_value") exitWith {"-"};
    [_value] call _fmt
};
if (_ace) then {
    _top = [_body, _top, _w, _rowH, "HEART RATE", ["ace_medical_heartRate", {str round (_this # 0)}] call _fnc_read] call FUNC(row);
    _top = [_body, _top, _w, _rowH, "BLOOD PRESSURE", ["ace_medical_bloodPressure", {
        (_this # 0) params [["_low", 0], ["_high", 0]];
        format ["%1/%2", round _high, round _low]
    }] call _fnc_read] call FUNC(row);
    _top = [_body, _top, _w, _rowH, "BLOOD", ["ace_medical_bloodVolume", {format ["%1 L", (round ((_this # 0) * 10)) / 10]}] call _fnc_read] call FUNC(row);
    _top = [_body, _top, _w, _rowH, "SPO2", ["ace_medical_spo2", {str round (_this # 0)}] call _fnc_read] call FUNC(row);
    _top = [_body, _top, _w, _rowH, "PAIN", ["ace_medical_pain", {str ((round ((_this # 0) * 10)) / 10)}] call _fnc_read] call FUNC(row);
} else {
    _top = [_body, _top, _w, _rowH, "DAMAGE", format ["%1 %2", round (damage _man * 100), "%"]] call FUNC(row);
};
_top = _top + PAD * HOST_H;

private _keys = [
    ["WAKE UP", {params ["_man"]; ["wake", _man] call FUNC(act)}, [_man]],
    ["HEAL FULL", {params ["_man"]; ["heal", _man] call FUNC(act)}, [_man]]
];
if (_ace) then {_keys = [["STABILIZE", {params ["_man"]; ["stabilize", _man] call FUNC(act)}, [_man]]] + _keys};
[_body, _top, _w, _rowH, _keys] call FUNC(buttons);
