#include "script_component.hpp"
/*
 * Author: YonV
 * A device item's name for a notice: its display name without the
 * "[TAC-BMS] " the arsenal shows, e.g. "Phone", "Tablet".
 *
 * Arguments:
 * 0: Device item class <STRING>
 *
 * Return Value:
 * Name <STRING>
 *
 * Example:
 * ["tacbft_devices_phone"] call tacbft_power_fnc_name
 *
 * Public: No
 */

params [["_class", "", [""]]];

private _name = getText (configFile >> "CfgWeapons" >> _class >> "displayName");
if (_name find BRAND_PREFIX isEqualTo 0) then {_name = _name select [count BRAND_PREFIX]};
[_name, _class] select (_name isEqualTo "")
