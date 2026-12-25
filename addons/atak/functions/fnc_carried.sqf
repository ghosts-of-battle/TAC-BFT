#include "script_component.hpp"
/*
 * Author: YonV
 * The frame of the ATAK the player carries, in the GPS slot or anywhere in his
 * uniform, vest or backpack (tacbft_devices_fnc_carries looks in both). With
 * two carried the first of ATAK_ITEMS wins.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Frame class in CfgTacbftDevices - "atakS20", "atakJugg" - or "" <STRING>
 *
 * Example:
 * private _frame = [] call tacbft_atak_fnc_carried
 *
 * Public: Yes
 */

if (!hasInterface || {isNull player}) exitWith {""};

private _all = (assignedItems player) + (items player);
private _at = ATAK_ITEMS findIf {(QUOTE(ADDON) + "_" + (_x # 0)) in _all};
if (_at < 0) exitWith {""};
(ATAK_ITEMS select _at) select 1
