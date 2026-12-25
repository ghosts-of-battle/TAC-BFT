#include "script_component.hpp"
/*
 * Author: YonV
 * On the machine where the unit lives, on the server's word (FUNC(srvAct)):
 * what has to be done there - damage, ammo, captive, arsenal, healing,
 * fuel, ammo in a vehicle, getting out, righting a vehicle (UNSTUCK), and
 * his FPS. Only taken from the server. Answers go back through the server
 * (FUNC(srvAnswer)).
 *
 * Arguments:
 * 0: The action <STRING>
 * 1: The unit or vehicle <OBJECT>
 * 2: Its arguments <ARRAY>
 * 3: The admin's machine, for the answer <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["heal", _man, [], _owner] remoteExecCall ["tacbft_app_adminpanel_fnc_cltLocal", _man]
 *
 * Public: No
 */

params [["_verb", "", [""]], ["_unit", objNull, [objNull]], ["_args", [], [[]]], ["_admin", SERVER_ID, [0]]];

if (!([] call EFUNC(common,fromServer)) || {isNull _unit}) exitWith {};

// Through the server (FUNC(srvAnswer)): the admin takes notes from it only.
private _fnc_answer = {
    params ["_text", ["_bad", false]];
    [_admin, _text, _bad] remoteExecCall [QFUNC(srvAnswer), SERVER_ID];
};
private _name = toUpper name _unit;

switch (_verb) do {
    case "god": {
        _args params [["_on", false, [false]]];
        _unit allowDamage !_on;
        if (!isNil "ace_common_fnc_statusEffect_set") then {
            [_unit, "blockDamage", QUOTE(ADDON), _on] call ace_common_fnc_statusEffect_set;
        };
    };
    case "ammo": {
        _args params [["_on", false, [false]]];
        private _id = _unit getVariable [QGVAR(ammoEH), -1];
        if (_id >= 0) then {_unit removeEventHandler ["Fired", _id]};
        _unit setVariable [QGVAR(ammoEH), [-1, _unit addEventHandler ["Fired", {_this call FUNC(ammoFired)}]] select _on];
    };
    case "invisible": {
        _args params [["_on", false, [false]]];
        _unit setCaptive _on;
    };
    case "arsenal": {
        closeDialog 2;
        if (ACE_ARSENAL) then {[_unit, _unit, true] call ace_arsenal_fnc_openBox} else {["Open", [true]] call BIS_fnc_arsenal};
        [format ["Opened the arsenal for %1.", _name]] call _fnc_answer;
    };
    // A SKILLS press (FUNC(tabSkills)): [place, value] - a level taken off
    // when he has it, given when he does not.
    case "skill": {
        _args params [["_index", 0, [0]], ["_value", 0, [0, false]]];
        private _skills = [_unit] call FUNC(skillsOf);
        private _now = _skills param [_index, 0];
        _skills set [_index, [_value, [0, false] select (_value isEqualType false)] select (_now isEqualTo _value)];
        [_unit, _skills] call FUNC(skillsSet);
        _skills params ["_medic", "_engineer", "_eod", "_uav"];
        private _words = [["", "MEDIC", "DOCTOR"] select _medic, ["", "ENGINEER", "ADV ENG"] select _engineer, ["", "EOD"] select _eod, ["", "UAV"] select _uav] select {_x isNotEqualTo ""};
        [format ["%1 this mission: %2.", _name, [_words joinString ", ", "NO SKILLS"] select (_words isEqualTo [])]] call _fnc_answer;
    };
    // [quiet]: HEAL ALL sends no answer (its one note is the server's).
    case "heal": {
        _args params [["_quiet", false, [false]]];
        if (ACE_MEDICAL) then {[_unit] call ace_medical_treatment_fnc_fullHealLocal} else {_unit setDamage 0};
        if (!_quiet) then {[format ["Healed %1.", _name]] call _fnc_answer};
    };
    case "wake": {
        if (ACE_MEDICAL) then {[_unit, false] call ace_medical_fnc_setUnconscious} else {_unit setUnconscious false};
        [format ["Woke %1.", _name]] call _fnc_answer;
    };
    case "stabilize": {
        if (!ACE_MEDICAL) exitWith {};
        private _passes = 0;
        while {(_unit getVariable ["ace_medical_woundBleeding", 0]) > 0 && _passes < STABILIZE_PASSES} do {
            {[_unit, _x, ACE_BANDAGE] call ace_medical_treatment_fnc_bandageLocal} forEach ACE_PARTS;
            _passes = _passes + 1;
        };
        private _still = (_unit getVariable ["ace_medical_woundBleeding", 0]) > 0;
        [[format ["%1 is not bleeding.", _name], format ["%1 is still bleeding.", _name]] select _still, _still] call _fnc_answer;
    };
    case "refuel": {
        _unit setFuel 1;
        ["Refuelled."] call _fnc_answer;
    };
    case "rearm": {
        _unit setVehicleAmmo 1;
        ["Rearmed."] call _fnc_answer;
    };
    case "dismount": {
        moveOut _unit;
    };
    // GO TO / BRING to a man in the air (FUNC(srvAct)): out of what he is in,
    // then a free seat in that aircraft; if none takes him, the place below.
    case "seat": {
        _args params [["_ride", objNull, [objNull]], ["_below", [], [[]], 3]];
        if (isNull _ride) exitWith {};
        if ((vehicle _unit) isNotEqualTo _unit) then {moveOut _unit};
        [{(vehicle (_this # 0)) isEqualTo (_this # 0)}, {
            params ["_unit", "_ride", "_below", "_admin", "_name"];
            private _what = toUpper getText (configOf _ride >> "displayName");
            if (_unit moveInAny _ride) exitWith {
                [_admin, format ["Put %1 in the %2.", _name, _what]] remoteExecCall [QFUNC(srvAnswer), SERVER_ID];
            };
            if (_below isNotEqualTo []) then {_unit setPosASL _below};
            [_admin, format ["No free seat in the %1: %2 is below it.", _what, _name], true] remoteExecCall [QFUNC(srvAnswer), SERVER_ID];
        }, [_unit, _ride, _below, _admin, _name], SEAT_WAIT] call CBA_fnc_waitUntilAndExecute;
    };
    // UNSTUCK (FUNC(srvAct)): wheels down, to the up the server worked out
    // at the new place.
    case "upright": {
        _args params [["_up", VECTOR_UP, [[]], 3]];
        _unit setVectorUp _up;
    };
    case "fps": {
        [_unit, round diag_fps] remoteExecCall [QFUNC(cltFps), _admin];
    };
};
