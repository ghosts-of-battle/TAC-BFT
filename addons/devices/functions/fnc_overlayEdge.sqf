#include "script_component.hpp"
/*
 * Author: YonV
 * Which edge of the screen a walking-view device sits against. The one BMS
 * Flight Panel has its edge setting, tacbft_devices_sideEdge, left by
 * default. The handhelds and the RDC sit along the bottom and have none; two
 * flight panels take both corners (FUNC(overlayDevices)).
 *
 * Arguments:
 * 0: Walking device, PANEL_DEVICE for the flight panels (FUNC(overlayDevice)) <STRING>
 *
 * Return Value:
 * "left" or "right"; "" for a device with no edge <STRING>
 *
 * Example:
 * ["side"] call tacbft_devices_fnc_overlayEdge
 *
 * Public: Yes
 */

params [["_device", "", [""]]];

if (_device isNotEqualTo PANEL_DEVICE) exitWith {""};
missionNamespace getVariable [QGVAR(sideEdge), EDGES select EDGE_INDEX_SIDE]
