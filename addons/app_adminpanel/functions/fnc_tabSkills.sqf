#include "script_component.hpp"
/*
 * Author: YonV
 * The SKILLS tab: the man's skills for this mission (user, 2026-12-22: "mission
 * skills, the admin tablet should be able to assign. So make me a medic for
 * this mission"). Each button is lit while he has it; a press gives it or
 * takes it (MEDIC and DOCTOR are one ACE medic level, ENGINEER and ADV ENG one
 * engineer level). Not kept past the mission: lasting skills by Steam ID and
 * by slot are TAC//UNIT's.
 *
 * Arguments:
 * 0: Body <CONTROL>
 * 1: Width <NUMBER>
 * 2: Row height <NUMBER>
 * 3: The man <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_body, _w, _rowH, _man] call tacbft_app_adminpanel_fnc_tabSkills
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_w", 0, [0]], ["_rowH", 0, [0]], ["_man", objNull, [objNull]]];

if (isNull _man) exitWith {
    [_body, [0, 0, _w, _rowH], "NO ONE IN IT.", ["dim"] call EFUNC(tacpad,theme), TEXT_BODY] call EFUNC(tacpad,drawText);
};

([_man] call FUNC(skillsOf)) params ["_medic", "_engineer", "_eod", "_uav"];
private _fnc_key = {
    params ["_label", "_index", "_value", "_on"];
    [_label, {
        params ["_man", "_index", "_value"];
        ["skill", _man, [_index, _value]] call FUNC(act);
        [{[] call FUNC(redraw)}, [], SKILLS_REDRAW_S] call CBA_fnc_waitAndExecute;
    }, [_man, _index, _value], _on]
};

private _top = [_body, 0, _w, _rowH, "THIS MISSION", "TAC//UNIT KEEPS THE LASTING ONES"] call FUNC(row);
_top = [_body, _top, _w, _rowH, [
    ["MEDIC", SKILL_MEDIC, 1, _medic isEqualTo 1] call _fnc_key,
    ["DOCTOR", SKILL_MEDIC, 2, _medic isEqualTo 2] call _fnc_key
]] call FUNC(buttons);
_top = [_body, _top, _w, _rowH, [
    ["ENGINEER", SKILL_ENGINEER, 1, _engineer isEqualTo 1] call _fnc_key,
    ["ADV ENG", SKILL_ENGINEER, 2, _engineer isEqualTo 2] call _fnc_key
]] call FUNC(buttons);
[_body, _top, _w, _rowH, [
    ["EOD", SKILL_EOD, true, _eod] call _fnc_key,
    ["UAV", SKILL_UAV, true, _uav] call _fnc_key
]] call FUNC(buttons);
