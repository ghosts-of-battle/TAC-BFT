#include "script_component.hpp"
/*
 * Author: YonV
 * The radios the player's radio layout may set (EFUNC(common,radioPlanRun)): his own
 * short range ones and the long range one on his back. A vehicle's is its
 * crew's, not his.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * [[mark key, radio], ...] <ARRAY>
 *
 * Example:
 * [] call tacbft_radio_tfar_fnc_planRadios
 *
 * Public: No
 */

// First the layout as TFAR's own default for radios given next (FUNC(defaults)).
[] call FUNC(defaults);

private _carried = ([KIND_LR] call FUNC(radios)) select {(_x # 0) isEqualTo unitBackpack player};
(([KIND_SR] call FUNC(radios)) apply {[_x, _x]})
+ (_carried apply {[netId (_x # 0), _x]})
