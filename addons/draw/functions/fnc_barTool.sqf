#include "script_component.hpp"
/*
 * Author: YonV
 * A MAP TOOLS button pressed (FUNC(toolsPanel)): a tacbft_maptools tool. Any
 * press ends the running tool first; the running tool's own cell only ends
 * it. CENTRE centres the map on you, CLEAR clears the tools' drawings, GO TO
 * GRID moves the map to the grid in the box beside it. The map is the
 * tablet's, or on a list host (HOST_LIST: the ATAK, the BMS handheld's big
 * screen) that host's - it looked only for the tablet's, so on the ATAK no
 * tool started (user, 2026-12-24: "Map tools, totally useless").
 *
 * Arguments:
 * 0: Tool id <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["ruler"] call tacbft_draw_fnc_barTool
 *
 * Public: No
 */

params [["_tool", "", [""]]];

private _display = [uiNamespace getVariable [QEGVAR(devices,display), displayNull], HOST_DISPLAY] select HOST_LIST;
private _map = _display displayCtrl IDC_HOST_MAP;
if (isNull _map || {isNil QEFUNC(maptools,start)}) exitWith {};

private _running = missionNamespace getVariable [QEGVAR(maptools,tool), ""];
[] call OPTFUNC(maptools,stop);
switch (_tool) do {
    case BAR_TOOL_CENTRE: {[_map] call OPTFUNC(maptools,centre)};
    case BAR_TOOL_CLEAR: {[] call OPTFUNC(maptools,clear)};
    case BAR_TOOL_GOTO: {
        if !([_map, uiNamespace getVariable [QGVAR(gridTyped), ""]] call OPTFUNC(maptools,goTo)) then {
            [NOTE_TITLE, "That is not a grid on this map.", NOTE_WARN] call EFUNC(notify,notify);
        };
    };
    default {
        if (_tool isNotEqualTo _running) then {[_tool] call OPTFUNC(maptools,start)};
    };
};
