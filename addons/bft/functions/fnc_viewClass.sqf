#include "script_component.hpp"
/*
 * Author: YonV
 * The class the layers are kept under: the device class of what is open, or
 * "vehicle" for the vehicle tablet, which keeps its own.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Device class <STRING>
 *
 * Example:
 * [] call tacbft_bft_fnc_viewClass
 *
 * Public: No
 */

if (!isNull (uiNamespace getVariable [QEGVAR(devices,display), displayNull])
    && {(missionNamespace getVariable [QEGVAR(devices,device), ""]) isEqualTo DEVICE_VEHICLE}) exitWith {CLASS_VEHICLE};
[] call FUNC(openClass)
