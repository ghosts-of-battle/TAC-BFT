#include "script_component.hpp"
/*
 * Author: YonV
 * A frame texture's width over its height (CfgTacbftDevices aspect): 1 for a
 * square texture, 2 for the 4096 x 2048 ones (the phone and the vehicle, whose
 * art is wider than 2048 and padded to a power of two by tools/gen_devices.py).
 *
 * Arguments:
 * 0: The frame's CfgTacbftDevices class <CONFIG>
 *
 * Return Value:
 * Width over height <NUMBER>
 *
 * Example:
 * [configFile >> "CfgTacbftDevices" >> "phone"] call tacbft_devices_fnc_frameAspect
 *
 * Public: No
 */

params [["_cfg", configNull, [configNull]]];

private _aspect = getNumber (_cfg >> "aspect");
[1, _aspect] select (_aspect > 0)
