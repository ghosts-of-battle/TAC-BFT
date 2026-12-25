#include "script_component.hpp"
/*
 * Author: YonV
 * Which TAC-BFT device item the player has in the GPS slot or, failing that,
 * anywhere in his uniform, vest or backpack (2026-12-24), if any:
 * the handheld and the RDC, then the flight items (user, 2026-12-22: "a pilot
 * phone", "pilot side devices", "dual pilot side devices"; 2026-12-24: two
 * flight panels with the F keys on the left or on the right one). With two at
 * once the first of DEVICE_ITEMS wins.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Item id - "phone", "rdc", "flightPhone", "flightSide", "flightDualLeft",
 * "flightDualRight" - or "" <STRING>
 *
 * Example:
 * private _item = [] call tacbft_devices_fnc_overlayItem
 *
 * Public: No
 */

if (!hasInterface || {isNull player}) exitWith {""};

// The GPS slot first, then anything carried (user, 2026-12-24: "devices that
// are in the regular inventory").
private _found = "";
{
    private _items = _x;
    private _at = DEVICE_ITEMS findIf {(QUOTE(ADDON) + "_" + _x) in _items};
    if (_at >= 0) exitWith {_found = DEVICE_ITEMS select _at};
} forEach [assignedItems player, items player];
_found
