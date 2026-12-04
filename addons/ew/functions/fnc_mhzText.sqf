#include "script_component.hpp"
/*
 * Author: YonV
 * Client: a frequency as the EW app writes it - three places below
 * MHZ_COARSE_ABOVE, whole MHz above it, a dash when there is none.
 *
 * Arguments:
 * 0: MHz <NUMBER>
 *
 * Return Value:
 * Text, without the unit <STRING>
 *
 * Example:
 * [2370] call tacbft_ew_fnc_mhzText
 *
 * Public: No
 */

params [["_mhz", 0, [0]]];

if (_mhz <= 0) exitWith {"--"};
if (_mhz >= MHZ_COARSE_ABOVE) then {str round _mhz} else {_mhz toFixed MHZ_DECIMALS}
