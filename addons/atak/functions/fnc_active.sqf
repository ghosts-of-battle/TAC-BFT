#include "script_component.hpp"
/*
 * Author: YonV
 * Whether the ATAK is the device up (user, 2026-12-24: "Players should have the
 * option to bring up their ATAK device or their battle management device"):
 * tablet display mode, an ATAK carried, not in an aircraft's crew (the battle
 * management flying view runs there, carried or not), and either no battle
 * management device carried or the ATAK picked (FUNC(switch)).
 *
 * The devices addon asks this: while it is true the BMS walking view stays
 * down (tacbft_devices_fnc_overlayDevices) and the tablet key brings up the
 * ATAK's full screen (tacbft_devices_fnc_fullScreen).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * The ATAK is up <BOOL>
 *
 * Example:
 * [] call tacbft_atak_fnc_active
 *
 * Public: Yes
 */

if (!hasInterface || {isNull player}) exitWith {false};
if (HOST_NATIVE) exitWith {false};
if (([] call FUNC(carried)) isEqualTo "") exitWith {false};
if ([] call EFUNC(devices,overlayFlying)) exitWith {false};
PICK_NOW isEqualTo PICK_ATAK || {!([] call FUNC(bmsCarried))}
