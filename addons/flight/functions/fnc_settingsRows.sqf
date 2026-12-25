#include "script_component.hpp"
/*
 * Author: YonV
 * SETTINGS > FLIGHT's rows (tacbft_tacpad_apps_fnc_appSettings): the units, the
 * JOKER and BINGO an aircraft starts with.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Rows [label, value, press or up, down, locked, marks, drop-down] <ARRAY>
 *
 * Example:
 * [] call tacbft_flight_fnc_settingsRows
 *
 * Public: No
 */

private _fnc_locked = {[_this] call EFUNC(tacpad_apps,settingLocked)};
private _fnc_limit = {
    params ["_label", "_setting"];
    private _fnc_step = {
        params ["_by"];
        compile format ["[%1, %2, %3, %4, 2] call %5", str _setting, _by, LIMIT_MIN, LIMIT_MAX, QEFUNC(tacpad_apps,settingStep)]
    };
    [
        _label,
        format ["%1%2", round ((missionNamespace getVariable [_setting, 0]) * PERCENT), "%"],
        [LIMIT_STEP] call _fnc_step,
        [-LIMIT_STEP] call _fnc_step,
        _setting call _fnc_locked
    ]
};

private _ids = [UNITS_AVIATION, UNITS_METRIC];
private _names = ["KNOTS, FEET, NM", "KM/H, M, KM"];
private _at = (_ids find GVAR(units)) max 0;
private _rows = [
    [
        "UNITS", _names select _at,
        compile format ["[%1, %2 param [_this # 1, %3]] call %4", str QGVAR(units), str _ids, str UNITS_AVIATION, QEFUNC(tacpad_apps,setSetting)],
        {},
        QGVAR(units) call _fnc_locked,
        ["<", ">"],
        [_names, _at, QGVAR(units)]
    ],
    ["JOKER STARTS AT", QGVAR(joker)] call _fnc_limit,
    ["BINGO STARTS AT", QGVAR(bingo)] call _fnc_limit
];
_rows
