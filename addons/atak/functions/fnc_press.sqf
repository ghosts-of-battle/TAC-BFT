#include "script_component.hpp"
/*
 * Author: YonV
 * A press on the ATAK's full screen: a round button, a tool in the row, a tile
 * in the menu, or one of the tablet's printed keys.
 *
 *     zoomIn, zoomOut   the map closer or wider
 *     centre            CENTRE ON ME: the map on you, following again
 *     compass           the heading line on or off (kept in the profile)
 *     home              the map alone: the open panel or app closes
 *     an app's id       its panel (FUNC(panel)) or the mod's app (FUNC(appRun));
 *                       pressed again, either closes (owner's test, 2026-12-24:
 *                       "I can't even close them")
 *
 * Arguments:
 * 0: The full screen <DISPLAY>
 * 1: What was pressed <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_display, "chat"] call tacbft_atak_fnc_press
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]], ["_id", "", [""]]];

if (isNull _display || _id isEqualTo "") exitWith {};
private _map = _display displayCtrl IDC_HOST_MAP;

switch (_id) do {
    case "zoomIn";
    case "zoomOut": {
        private _scale = (ctrlMapScale _map * ([1 / ZOOM_STEP, ZOOM_STEP] select (_id isEqualTo "zoomIn"))) max ZOOM_MIN min ZOOM_MAX;
        (ctrlPosition _map) params ["_mx", "_my", "_mw", "_mh"];
        _map ctrlMapAnimAdd [0, _scale, _map ctrlMapScreenToWorld [_mx + _mw / 2, _my + _mh / 2]];
        ctrlMapAnimCommit _map;
    };
    case "centre": {
        _display setVariable [QGVAR(follow), true];
        _display setVariable [QGVAR(followAt), []];
        _map ctrlMapAnimAdd [0, ctrlMapScale _map, getPosASL (call CBA_fnc_currentUnit)];
        ctrlMapAnimCommit _map;
    };
    case ACE_ID: {
        [ACE_APP, [], true] call EFUNC(tacpad,openApp);
    };
    case "compass": {
        [HEADING_SETTING, !HEADING_NOW] call FUNC(setting);
    };
    case "home": {
        [_display, ""] call FUNC(panel);
        [] call EFUNC(tacpad,appClose);
    };
    default {
        private _entry = (APPS + [MENU_ITEM]) select {(_x # 0) isEqualTo _id};
        if (_entry isEqualTo []) exitWith {};
        if (((_entry # 0) # 3) isEqualTo "app") exitWith {
            if (GVAR(appOpen) isEqualTo _id && {(uiNamespace getVariable [QEGVAR(tacpad,appCurrent), ""]) isNotEqualTo ""}) exitWith {
                [] call EFUNC(tacpad,appClose);
            };
            [_display, _id] call FUNC(appRun);
        };
        [_display, ["", _id] select (GVAR(panel) isNotEqualTo _id)] call FUNC(panel);
    };
};
