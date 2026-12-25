#include "script_component.hpp"
/*
 * Author: YonV
 * The devices whose screen is up now, so their battery runs down:
 *
 *   the tablet     its dialog is open in any frame but the vehicle's, and
 *                  the [TAC-BFT] Tablet is carried
 *   walking view   the phone, side devices, RDC or flight item in use
 *                  (tacbft_devices_overlayUp, tacbft_devices_fnc_overlayItem),
 *                  or its full screen (tacbft_atak_bms)
 *   ATAK           its walking view or full screen is up (tacbft_atak_up),
 *                  not the handheld's full screen it lends
 *
 * In an aircraft's crew nothing: the aircraft powers the devices, as the
 * vehicle powers the vehicle tablet.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Device classes <ARRAY>
 *
 * Example:
 * private _using = [] call tacbft_power_fnc_inUse
 *
 * Public: No
 */

if (!hasInterface || {isNull player}) exitWith {[]};
if ([] call EFUNC(devices,overlayFlying)) exitWith {[]};

private _carried = [] call FUNC(carried);
if (_carried isEqualTo []) exitWith {[]};

private _using = [];

private _tablet = uiNamespace getVariable [QEGVAR(devices,display), displayNull];
if (!isNull _tablet
    && {(missionNamespace getVariable [QEGVAR(devices,device), ""]) isNotEqualTo VEHICLE_FRAME}
    && {TABLET_CLASS in _carried}) then {
    _using pushBack TABLET_CLASS;
};

private _bmsBig = missionNamespace getVariable [QEGVAR(atak,bms), false];
if ((missionNamespace getVariable [QEGVAR(devices,overlayUp), []]) isNotEqualTo [] || _bmsBig) then {
    private _item = [] call EFUNC(devices,overlayItem);
    private _class = DEVICES_PATCH + "_" + _item;
    if (_item isNotEqualTo "" && {_class in _carried}) then {_using pushBackUnique _class};
};

if ((missionNamespace getVariable [QEGVAR(atak,up), false]) && !_bmsBig) then {
    private _at = GVAR(atakClasses) findIf {_x in _carried};
    if (_at >= 0) then {_using pushBackUnique (GVAR(atakClasses) select _at)};
};

_using
