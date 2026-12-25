#include "script_component.hpp"
/*
 * Author: YonV
 * The device class of the device in front of the player: the tablet dialog's
 * when it is up, else the walking view's, else "full".
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Device class <STRING>
 *
 * Example:
 * [] call tacbft_bft_fnc_openClass
 *
 * Public: No
 */

if (isNil QEFUNC(devices,deviceClass)) exitWith {CLASS_FULL};
if (!isNull (uiNamespace getVariable [QEGVAR(devices,display), displayNull])) exitWith {
    [missionNamespace getVariable [QEGVAR(devices,device), ""]] call EFUNC(devices,deviceClass)
};
private _walking = missionNamespace getVariable [QEGVAR(devices,overlayClass), ""];
[_walking, CLASS_FULL] select (_walking isEqualTo "")
