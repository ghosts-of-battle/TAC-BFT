#include "script_component.hpp"
/*
 * Author: YonV
 * Puts one radio carried on a channel: a chip pressed on its row, or a channel
 * key (tacbft_devices_fnc_radioChip). Through the radio mod's own setters, so
 * its events fire.
 *
 * Arguments:
 * 0: Radio, as FUNC(netRadios) gives it <STRING, ARRAY>
 * 1: Channel, 1-based <NUMBER>
 *
 * Return Value:
 * Set <BOOL>
 *
 * Example:
 * [_radio, 3] call tacbft_common_fnc_radioSetChannel
 *
 * Public: Yes
 */

params [["_radio", "", ["", []]], ["_channel", 0, [0]]];

if (!hasInterface || _channel < 1 || _radio isEqualTo "" || _radio isEqualTo []) exitWith {false};

switch ([] call FUNC(netSystem)) do {
    case NET_SYSTEM_ACRE: {
        if !(_radio isEqualType "") exitWith {false};
        // A rack radio of the seat not yet in use (FUNC(netRadios)): use it.
        [_radio] call FUNC(acreUseRack);
        [_radio, _channel] call acre_api_fnc_setRadioChannel;
        true
    };
    case NET_SYSTEM_TFAR: {
        if (_radio isEqualType []) exitWith {
            if (count _radio < TFAR_LR_RADIO_PARTS) exitWith {false};
            [_radio, _channel - 1] call TFAR_fnc_setLrChannel;
            true
        };
        [_radio, _channel - 1] call TFAR_fnc_setSwChannel;
        true
    };
    default {false};
}
