#include "script_component.hpp"
/*
 * Author: YonV
 * Whether the watch is paired: the player carries a phone, side device, RDC or
 * Android (tacbft_bft_fnc_carriesDevice), or sits in a vehicle with its
 * mounted set. Unpaired, the Squad and Net screens leave the cycle
 * (docs/DESIGN_WATCH.md section 6).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Paired <BOOL>
 *
 * Example:
 * [] call tacbft_wrist_fnc_paired
 *
 * Public: No
 */

if (isNil QEFUNC(bft,carriesDevice)) exitWith {false};
vehicle ACE_player isNotEqualTo ACE_player || {[ACE_player] call EFUNC(bft,carriesDevice)}
