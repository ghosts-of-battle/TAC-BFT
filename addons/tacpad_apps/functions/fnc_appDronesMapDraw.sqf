#include "script_component.hpp"
/*
 * Author: YonV
 * The DRONES board's MAP layer (Draw on the host's map, FUNC(appDronesMapHook)),
 * while DRONES is open on MAP. In the tacpad theme:
 *
 *   every drone of the side   a UAV symbol at its position, turned to its
 *                             heading, with its name - the theme's green; one
 *                             MCS jams in the accent, ringed
 *   the picked drone          in the accent, with its route: a line from the
 *                             drone through every waypoint still ahead, each
 *                             waypoint a numbered dot (waypoints of a group
 *                             another machine owns are read as the engine
 *                             reports them there - not checked in MP)
 *
 * The rows are the board's own (FUNC(appDronesData)), read every
 * DRONES_HUD_TICK rather than every frame; positions are read every frame.
 *
 * Arguments:
 * 0: Map control <CONTROL>
 *
 * Return Value:
 * None
 *
 * Example:
 * _map ctrlAddEventHandler ["Draw", {_this call tacbft_tacpad_apps_fnc_appDronesMapDraw}]
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]]];

if ((uiNamespace getVariable [QEGVAR(tacpad,appCurrent), ""]) isNotEqualTo "drones") exitWith {};
if ((uiNamespace getVariable [QGVAR(dronesTab), DRONES_TAB_MAP]) isNotEqualTo DRONES_TAB_MAP) exitWith {};

private _accent = ["accent"] call EFUNC(tacpad,theme);
private _green = ["swatchGreen"] call EFUNC(tacpad,theme);
private _icon = getText (configFile >> "CfgMarkers" >> DRONES_MAP_ICON_CLASS >> "icon");
private _wpIcon = getText (configFile >> "CfgMarkers" >> DRONES_MAP_WP_CLASS >> "icon");
private _pick = uiNamespace getVariable [QGVAR(dronesPick), objNull];

(uiNamespace getVariable [QGVAR(dronesMapRows), [-1, []]]) params ["_rowsAt", "_rows"];
if (diag_tickTime - _rowsAt > DRONES_HUD_TICK) then {
    _rows = [] call FUNC(appDronesData);
    uiNamespace setVariable [QGVAR(dronesMapRows), [diag_tickTime, _rows]];
};

{
    _x params ["_uav", "_name"];
    private _jammed = (_x param [14, ""]) isNotEqualTo "";
    private _picked = _uav isEqualTo _pick;
    private _rgba = [_green, _accent] select (_picked || _jammed);
    private _pos = getPosASL _uav;
    _map drawIcon [_icon, _rgba, _pos, DRONES_MAP_ICON, DRONES_MAP_ICON, getDir _uav, " " + _name, 1, DRONES_MAP_TEXT, DRONES_MAP_FONT, "right"];
    if (_jammed) then {
        _map drawEllipse [_pos, DRONES_ORBIT_RADIUS / 2, DRONES_ORBIT_RADIUS / 2, 0, _accent, ""];
    };

    if (_picked) then {
        private _grp = group _uav;
        private _wps = waypoints _grp;
        private _from = _pos;
        for "_i" from (currentWaypoint _grp) to (count _wps - 1) do {
            private _at = waypointPosition [_grp, _i];
            if (_at isEqualTo [0, 0, 0]) then {continue};
            _map drawLine [_from, _at, _accent];
            _map drawIcon [_wpIcon, _accent, _at, DRONES_MAP_WP, DRONES_MAP_WP, 0, format [" %1", _i], 1, DRONES_MAP_TEXT, DRONES_MAP_FONT, "right"];
            _from = _at;
        };
    };
} forEach (_rows select {alive (_x select 0)});
