#include "script_component.hpp"
/*
 * Author: YonV
 * The radios the player's radio layout may set (EFUNC(common,radioPlanRun)): the ones
 * he carries that ACRE has started. A volume below 0 is one it has not.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * [[mark key, radio], ...] <ARRAY>
 *
 * Example:
 * [] call tacbft_radio_acre_fnc_planRadios
 *
 * Public: No
 */

(([] call acre_api_fnc_getCurrentRadioList) select {
    _x isEqualType "" && {([_x] call acre_api_fnc_getRadioVolume) >= 0}
}) apply {[_x, _x]}
