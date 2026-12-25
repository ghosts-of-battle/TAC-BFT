#include "script_component.hpp"
/*
 * Author: YonV
 * The frame a tablet wears: its own, except the vehicle tablet in an aircraft,
 * which wears the flight frame (docs/new/DESIGN_DEVICES.md views 4 and 5), and
 * in a boat or a sub, which wears the boat frame (user, 2026-12-24). The
 * device stays the vehicle tablet - its bar, ON BOARD and the vehicle app are
 * the same - only the frame changes.
 *
 * Arguments:
 * 0: Device class in CfgTacbftDevices <STRING>
 * 1: The vehicle the tablet belongs to <OBJECT> (optional, default objNull)
 *
 * Return Value:
 * Frame class in CfgTacbftDevices <STRING>
 *
 * Example:
 * [tacbft_devices_device, tacbft_devices_vehicle] call tacbft_devices_fnc_frameClass
 *
 * Public: No
 */

params [["_device", "", [""]], ["_vehicle", objNull, [objNull]]];

if (_device isNotEqualTo VEHICLE_DEVICE) exitWith {_device};
if (_vehicle isKindOf FLY_KIND) exitWith {FLIGHT_FRAME};
// A boat or a sub: the boat frame.
[_device, BOAT_FRAME] select (_vehicle isKindOf BOAT_KIND)
