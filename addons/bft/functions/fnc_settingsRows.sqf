#include "script_component.hpp"
/*
 * Author: YonV
 * SETTINGS > BFT (user, 2026-12-13: "combine settings, bft settings, and filters
 * in to settings"; it was an app of its own): who shows on the map and how.
 * The filters are the player's profile (FUNC(setFilter)); the rest are his CBA
 * settings. The layers are the LAYERS app's. The fratricide warning is
 * always on the page.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Rows, as tacbft_tacpad_apps_fnc_appSettings draws them <ARRAY>
 *
 * Example:
 * [] call tacbft_bft_fnc_settingsRows
 *
 * Public: No
 */

// A filter as a drop-down.
private _fnc_filter = {
    params ["_label", "_key", "_values", "_names"];
    [
        _label, "",
        compile format ["[%1, %2 param [_this # 1, 0]] call %3; [{['settings'] call %4}] call CBA_fnc_execNextFrame", str _key, _values, QFUNC(setFilter), QEFUNC(tacpad,openApp)],
        {}, false, ["<", ">"],
        [_names, (_values find ([_key] call FUNC(filter))) max 0, _key]
    ]
};

private _fnc_switch = {
    params ["_label", "_setting"];
    private _on = missionNamespace getVariable [_setting, false];
    [
        _label, ["OFF", "ON"] select _on,
        compile format ["[%1, %2] call %3", str _setting, !_on, QEFUNC(tacpad_apps,setSetting)],
        {}, [_setting] call EFUNC(tacpad_apps,settingLocked)
    ]
};

private _fnc_fade = {
    params ["_step"];
    compile format ["[%1, %2, %3, %4, 0] call %5", str QGVAR(staleFade), _step, STALE_FADE_MIN, STALE_FADE_MAX, QEFUNC(tacpad_apps,settingStep)]
};

[
    [FRATRICIDE_WARNING, "", {}],
    ["SHOW FRIENDLIES", FILTER_FRIENDLY, [FRIENDLY_ALL, FRIENDLY_SQUAD, FRIENDLY_NONE], ["ALL", "MY SQUAD", "NONE"]] call _fnc_filter,
    ["SHOW ENEMY", FILTER_ENEMY, [ENEMY_ALL, ENEMY_NONE], ["ALL", "NONE"]] call _fnc_filter,
    ["SHOW A GROUP AS", FILTER_GROUPS, [GROUPS_EACH, GROUPS_ROLLED], ["EACH MAN", "ONE ICON"]] call _fnc_filter,
    ["HOW FAR", FILTER_RANGE, [RANGE_ALL, RANGE_NEARBY], ["ANY RANGE", format ["WITHIN %1 M", GVAR(nearbyRadius)]]] call _fnc_filter,
    ["HIDE ENEMY REPORTS OLDER THAN", FILTER_MAX_AGE, MAX_AGES, MAX_AGES apply {["NEVER", format ["%1 MIN", _x]] select (_x > 0)}] call _fnc_filter,
    [
        "NAMES", LABEL_NAMES param [LABEL_CHOICES find GVAR(trackLabels), ""],
        compile format ["[%1, %2 param [_this # 1, 0]] call %3", str QGVAR(trackLabels), LABEL_CHOICES, QEFUNC(tacpad_apps,setSetting)],
        {}, [QGVAR(trackLabels)] call EFUNC(tacpad_apps,settingLocked), ["<", ">"],
        [LABEL_NAMES, (LABEL_CHOICES find GVAR(trackLabels)) max 0, QGVAR(trackLabels)]
    ],
    [
        "SQUAD ON THE MAP", MEMBER_LABEL_NAMES param [MEMBER_LABEL_CHOICES find GVAR(memberLabel), ""],
        compile format ["[%1, %2 param [_this # 1, 0]] call %3", str QGVAR(memberLabel), MEMBER_LABEL_CHOICES, QEFUNC(tacpad_apps,setSetting)],
        {}, [QGVAR(memberLabel)] call EFUNC(tacpad_apps,settingLocked), ["<", ">"],
        [MEMBER_LABEL_NAMES, (MEMBER_LABEL_CHOICES find GVAR(memberLabel)) max 0, QGVAR(memberLabel)]
    ],
    [
        "OLD MARKS FADE TO", format ["%1%2", round GVAR(staleFade), "%"],
        [STALE_FADE_STEP] call _fnc_fade, [-STALE_FADE_STEP] call _fnc_fade,
        [QGVAR(staleFade)] call EFUNC(tacpad_apps,settingLocked)
    ],
    ["HIDE MY OWN GROUP'S MARKER", QGVAR(hideOwnGroup)] call _fnc_switch,
    ["RUNWAY APPROACH CONES", QGVAR(showApproachCones)] call _fnc_switch
]
