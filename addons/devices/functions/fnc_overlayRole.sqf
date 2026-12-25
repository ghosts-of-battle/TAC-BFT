#include "script_component.hpp"
/*
 * Author: YonV
 * A walking-view slot's part on two panels (FUNC(overlayPair)).
 *
 * Arguments:
 * 0: Slot, 0 or 1 <NUMBER>
 *
 * Return Value:
 * PAIR_ROLE_MAIN (the app panel, with the F keys), PAIR_ROLE_EXT (the map), "" alone <STRING>
 *
 * Example:
 * [1] call tacbft_devices_fnc_overlayRole
 *
 * Public: No
 */

params [["_slot", 0, [0]]];

private _pair = [] call FUNC(overlayPair);
if (_pair isEqualTo []) exitWith {""};
[PAIR_ROLE_EXT, PAIR_ROLE_MAIN] select (_slot isEqualTo (_pair # 0))
