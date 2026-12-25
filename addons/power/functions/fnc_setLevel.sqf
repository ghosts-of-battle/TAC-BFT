#include "script_component.hpp"
/*
 * Author: YonV
 * Sets a device's battery on the player. Kept on this machine every tick and
 * sent to the others only when the whole percent changes, so the drain does
 * not flood the network.
 *
 * Arguments:
 * 0: Device item class <STRING>
 * 1: Level, 0..1 <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["tacbft_devices_phone", 1] call tacbft_power_fnc_setLevel
 *
 * Public: No
 */

params [["_class", "", [""]], ["_level", LEVEL_FULL, [0]]];

if (isNull player || _class isEqualTo "") exitWith {};
private _name = LEVEL_VAR(_class);
_level = (_level max LEVEL_FLAT) min LEVEL_FULL;
private _old = player getVariable [_name, LEVEL_FULL];
private _public = floor (_old * PERCENT) isNotEqualTo floor (_level * PERCENT);
player setVariable [_name, _level, _public];
