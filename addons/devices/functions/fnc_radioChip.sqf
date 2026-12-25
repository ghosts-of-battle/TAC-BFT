#include "script_component.hpp"
/*
 * Author: YonV
 * A radio chip pressed, or a channel key (FUNC(netSelect), FUNC(netMute)): the
 * radio of that row goes to that chip's channel (FUNC(netChannels),
 * tacbft_common_fnc_radioSetChannel). A key's chip off the page shown turns the
 * walking view's rows to its page.
 *
 * Arguments:
 * 0: Row, 0-based <NUMBER>
 * 1: Chip, 1-based <NUMBER>
 *
 * Return Value:
 * Set <BOOL>
 *
 * Example:
 * [0, 3] call tacbft_devices_fnc_radioChip
 *
 * Public: No
 */

params [["_row", 0, [0]], ["_chip", 0, [0]]];

(([] call FUNC(netChannels)) param [_row, []]) params [["_short", ""], ["_radio", ""], ["_chips", []]];
private _number = (_chips param [_chip - 1, []]) param [4, 0];
if (_number < 1) exitWith {
    INFO_3("radio chip %1 of row %2: no channel there (%3 chips)",_chip,_row,count _chips);
    false
};
if !([_radio, _number] call EFUNC(common,radioSetChannel)) exitWith {
    INFO_3("radio chip %1: %2 refused channel %3",_chip,_radio,_number);
    false
};
GVAR(netPage) = floor ((_chip - 1) / RADIO_OVERLAY_CHIPS);
[] call FUNC(overlayTick);
true
