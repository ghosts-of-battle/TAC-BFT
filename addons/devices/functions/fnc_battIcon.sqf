#include "script_component.hpp"
/*
 * Author: YonV
 * The battery picture for a charge level: full, three quarters, half, a
 * quarter or empty, the nearest at or under the level, so the icon matches
 * the percentage beside it (user, 2026-12-24: "the icon's showing it's half
 * full, but the percentage says 99%"). Used by the walking view's BATT cell,
 * the ATAK and the battle management handheld's full screen.
 *
 * Arguments:
 * 0: Charge, 0..1 <NUMBER>
 *
 * Return Value:
 * Texture path <STRING>
 *
 * Example:
 * [0.99] call tacbft_devices_fnc_battIcon
 *
 * Public: No
 */

params [["_level", 1, [0]]];

private _at = BATT_LEVELS findIf {_level >= _x # 0};
(BATT_LEVELS param [_at, BATT_LEVELS select -1]) # 1
