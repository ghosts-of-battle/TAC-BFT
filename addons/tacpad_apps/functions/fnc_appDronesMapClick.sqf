#include "script_component.hpp"
/*
 * Author: YonV
 * A press on the host's map while DRONES is open on MAP and holds the map
 * (EGVAR(tacpad,appMapClaim) "drones"; FUNC(appDronesMapHook)):
 *
 *   left, a mode armed   GO TO / ADD WAYPOINT takes the point
 *                        (FUNC(appDronesAction) "point", through the gate)
 *   left, nothing armed  picks the side's drone nearest the press within
 *                        DRONES_MAP_PICK_PX; a press on open map does nothing
 *   right                disarms an armed mode
 *
 * The board redraws next frame. The press is never consumed: the map keeps
 * its own drag and zoom.
 *
 * Arguments:
 * 0: Map control <CONTROL>
 * 1: Mouse button <NUMBER>
 * 2: Screen x <NUMBER>
 * 3: Screen y <NUMBER>
 *
 * Return Value:
 * false <BOOL>
 *
 * Example:
 * _map ctrlAddEventHandler ["MouseButtonDown", {_this call tacbft_tacpad_apps_fnc_appDronesMapClick}]
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]], ["_button", -1, [0]], ["_mx", 0, [0]], ["_my", 0, [0]]];

if ((uiNamespace getVariable [QEGVAR(tacpad,appMapClaim), ""]) isNotEqualTo "drones") exitWith {false};
if ((uiNamespace getVariable [QGVAR(dronesTab), DRONES_TAB_MAP]) isNotEqualTo DRONES_TAB_MAP) exitWith {false};

private _armed = uiNamespace getVariable [QGVAR(dronesMapMode), ""];
private _redraw = {
    {["drones"] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
};

if (_button isEqualTo DRONES_MOUSE_CANCEL) exitWith {
    if (_armed isNotEqualTo "") then {
        uiNamespace setVariable [QGVAR(dronesMapMode), ""];
        ["DRONES", "Cancelled.", "normal"] call EFUNC(messaging,notify);
        call _redraw;
    };
    false
};
if (_button isNotEqualTo DRONES_MOUSE_PICK) exitWith {false};

private _pick = uiNamespace getVariable [QGVAR(dronesPick), objNull];
if (_armed isNotEqualTo "") exitWith {
    ["point", _pick, _map ctrlMapScreenToWorld [_mx, _my]] call FUNC(appDronesAction);
    call _redraw;
    false
};

// THE NEAREST DRONE UNDER THE PRESS, in screen pixels.
private _best = objNull;
private _bestPx = DRONES_MAP_PICK_PX;
{
    private _at = _map ctrlMapWorldToScreen (getPosASL (_x select 0));
    private _px = sqrt ((((_at select 0) - _mx) / pixelW) ^ 2 + (((_at select 1) - _my) / pixelH) ^ 2);
    if (_px < _bestPx) then {
        _bestPx = _px;
        _best = _x select 0;
    };
} forEach ([] call FUNC(appDronesData));

if (!isNull _best) then {
    uiNamespace setVariable [QGVAR(dronesPick), _best];
    call _redraw;
};
false
