#include "script_component.hpp"
/*
 * Author: YonV
 * Whether the player carries one TAC-BFT device item anywhere: the GPS slot,
 * the uniform, the vest or the backpack (user, 2026-12-24: devices "in the
 * regular inventory" as well as the GPS slot).
 *
 * Arguments:
 * 0: Item id, the class name without the addon prefix, e.g. "tablet" <STRING>
 *
 * Return Value:
 * Carried <BOOL>
 *
 * Example:
 * ["tablet"] call tacbft_devices_fnc_carries
 *
 * Public: Yes
 */

params [["_id", "", [""]]];

if (isNull player || _id isEqualTo "") exitWith {false};
private _class = QUOTE(ADDON) + "_" + _id;
_class in (assignedItems player) || {_class in (items player)}
