#include "script_component.hpp"
/*
 * Author: YonV
 * DRONES, the board (docs/DESIGN_TABLET_APPS.md, DRONES), laid out after the
 * MCS UAV station (user, 2026-11-27) in the tacpad's own theme:
 *
 *   MAP     the host's own map IS the map - an app cannot host a map control
 *           of its own (tacbft_devices dialog.hpp) - so the board docks as a
 *           column on the right (EFUNC(tacpad,appFrame), APP_DOCK_RIGHT) and
 *           the map beside it shows the side's drones and the picked one's
 *           route (FUNC(appDronesMapDraw)). The board holds the map
 *           (EGVAR(tacpad,appMapClaim)) while MAP is open: a click on a drone
 *           picks it, an armed GO TO / ADD WAYPOINT takes the click as its
 *           point, a right click disarms (FUNC(appDronesMapClick)). The column:
 *           OWN DRONES, the picked drone's card and its buttons
 *           (FUNC(appDronesMap)).
 *   CAMERA  FLEET (left) and the picked drone's FEED (right) - its camera,
 *           live, with its HUD and the control buttons (FUNC(appDronesFleet),
 *           FUNC(appDronesFeed)).
 *   AIR PICTURE  every drone in the air the side's sensors have - the
 *           intrusion suite's receiver sweep and, with Military Container
 *           Systems loaded, the side's MCS radar masts (FUNC(appDronesAir)).
 *
 * Rows: FUNC(appDronesData). The picture: FUNC(appDronesCamera), which also
 * cleans the camera up when the app closes. Buttons: FUNC(appDronesAction).
 * Drawn inside the tablet and on the vanilla map alike.
 *
 * Arguments (app handler):
 * 0: Map display <DISPLAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["drones", [], true] call tacbft_tacpad_fnc_openApp
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]]];

if (isNull _display) exitWith {};

private _tab = uiNamespace getVariable [QGVAR(dronesTab), DRONES_TAB_MAP];
if ((DRONES_TABS findIf {(_x select 0) isEqualTo _tab}) < 0) then {_tab = DRONES_TAB_MAP};
private _onMap = _tab isEqualTo DRONES_TAB_MAP;

([
    _display, "DRONES", [PAGE_W, DRONES_DOCK_W] select _onMap, PAGE_H, false, ["", APP_DOCK_RIGHT] select _onMap
] call EFUNC(tacpad,appFrame)) params ["", "_body"];
if (isNull _body) exitWith {};

// THE MAP IS THE BOARD'S WHILE MAP IS OPEN, and nobody's otherwise: a click
// there picks or places instead of closing the app (EFUNC(tacpad,appExits)).
// An armed mode does not outlive the tab.
uiNamespace setVariable [QEGVAR(tacpad,appMapClaim), ["", "drones"] select _onMap];
if (!_onMap) then {uiNamespace setVariable [QGVAR(dronesMapMode), ""]};
[_display displayCtrl IDC_HOST_MAP] call FUNC(appDronesMapHook);

(ctrlPosition _body) params ["", "", "_w", "_h"];
private _rowH = ROW_H * EGVAR(tacpad,textScale) * EGVAR(tacpad,uiScale) * HOST_H;
private _pad = PAD * HOST_W;
private _padY = PAD * HOST_H;

private _fleet = [] call FUNC(appDronesData);

// THE PICK: the drone the card and the feed show. The one linked to the
// player when nothing is picked, else the first; a pick that has gone falls
// back the same way.
private _pick = uiNamespace getVariable [QGVAR(dronesPick), objNull];
if ((_fleet findIf {(_x select 0) isEqualTo _pick}) < 0) then {
    private _i = _fleet findIf {_x select 6};
    _pick = if (_i >= 0) then {(_fleet select _i) select 0} else {(_fleet param [0, [objNull]]) select 0};
    uiNamespace setVariable [QGVAR(dronesPick), _pick];
};

[
    _body, [_pad, _padY, _w - 2 * _pad, _rowH * 1.2], DRONES_TABS, _tab, QGVAR(dronesTab), "drones"
] call FUNC(appPageTabs);

private _top = _padY * 3 + _rowH * 1.2;
private _fullH = _h - _top - _padY;
private _ctx = createHashMapFromArray [["fleet", _fleet], ["pick", _pick], ["rowH", _rowH]];

switch (_tab) do {
    case DRONES_TAB_CAMERA: {
        private _leftW = (_w - 3 * _pad) * PAGE_SPLIT_DRONES;
        private _rightX = _pad * 2 + _leftW;
        [_body, [_pad, _top, _leftW, _fullH], _ctx] call FUNC(appDronesFleet);
        [_body, [_rightX, _top, _w - _rightX - _pad, _fullH], _ctx] call FUNC(appDronesFeed);
    };
    case DRONES_TAB_AIR: {
        ["stop"] call FUNC(appDronesCamera);
        [_body, [_pad, _top, _w - 2 * _pad, _fullH], _ctx] call FUNC(appDronesAir);
    };
    default {
        ["stop"] call FUNC(appDronesCamera);
        [_body, [_pad, _top, _w - 2 * _pad, _fullH], _ctx] call FUNC(appDronesMap);
    };
};

// LIVE: redraw only when what the board says changed (FUNC(appDronesKey)) -
// the picture, its HUD and the map layer keep themselves current without a
// rebuild.
uiNamespace setVariable [QGVAR(dronesSeen), [] call FUNC(appDronesKey)];

private _existing = uiNamespace getVariable [QGVAR(dronesPFH), -1];
if (_existing >= 0) then {
    [_existing] call CBA_fnc_removePerFrameHandler;
};

uiNamespace setVariable [QGVAR(dronesPFH), [{
    params ["", "_handle"];

    if !(["drones"] call EFUNC(tacpad,appAlive)) exitWith {
        [_handle] call CBA_fnc_removePerFrameHandler;
        uiNamespace setVariable [QGVAR(dronesPFH), -1];
        uiNamespace setVariable [QGVAR(dronesMapMode), ""];
        ["stop"] call FUNC(appDronesCamera);
    };

    if !([] call EFUNC(tacpad,appIdle)) exitWith {};
    if (([] call FUNC(appDronesKey)) isEqualTo (uiNamespace getVariable [QGVAR(dronesSeen), ""])) exitWith {};

    ["drones"] call EFUNC(tacpad,openApp);
}, DRONES_REFRESH, []] call CBA_fnc_addPerFrameHandler];
