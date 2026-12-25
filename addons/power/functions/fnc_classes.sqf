#include "script_component.hpp"
/*
 * Author: YonV
 * The device items with a battery, from config: every item in the devices'
 * CfgPatches weapons[] (phone, side devices, RDC, flight items, tablet), and
 * the ATAK addon's when it is loaded. Read, not typed, so a new device item
 * listed there gets a battery with no edit here.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * [all device classes, the ATAK ones among them] <ARRAY>
 *
 * Example:
 * ([] call tacbft_power_fnc_classes) params ["_all", "_atak"]
 *
 * Public: No
 */

private _fnc_read = {
    private _patch = configFile >> "CfgPatches" >> _this;
    if (!isClass _patch) exitWith {[]};
    (getArray (_patch >> "weapons")) select {isClass (configFile >> "CfgWeapons" >> _x)}
};

private _atak = ATAK_PATCH call _fnc_read;
[(DEVICES_PATCH call _fnc_read) + _atak, _atak]
