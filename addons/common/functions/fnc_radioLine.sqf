#include "script_component.hpp"
/*
 * Author: YonV
 * One radio setting's line as channels (FUNC(radioPlan)): a comma between
 * channels, in each the last word the number and the rest the name -
 * "PLT 100, SQD 1 111" is PLT on 100 and SQD 1 on 111. On a radio that takes a
 * frequency the number is MHz and the channel is its place in the line (1, 2,
 * 3...); on the PRC-343 the number is its channel, its frequencies fixed. A
 * channel with no number is named in the RPT and skipped.
 *
 * Arguments:
 * 0: The line <STRING>
 * 1: The number is the channel, not a frequency <BOOL>
 *
 * Return Value:
 * Channels [[number, name, tx MHz, rx MHz, power mW], ...]; tx / rx 0 keep
 * the radio's own, power always 0 <ARRAY>
 *
 * Example:
 * ["PLT 16, SQD 1 1", true] call tacbft_common_fnc_radioLine
 *
 * Public: No
 */

params [["_line", "", [""]], ["_isChannel", false, [false]]];

private _channels = [];
{
    private _words = _x splitString RADIO_LINE_WORD;
    if (_words isEqualTo []) then {continue};
    private _number = parseNumber (_words deleteAt (count _words - 1));
    if (_number <= 0) then {
        WARNING_1(RADIO_LINE_BAD,trim _x);
        continue;
    };
    private _name = _words joinString RADIO_LINE_WORD;
    if (_isChannel) then {
        _channels pushBack [round _number, _name, 0, 0, 0];
    } else {
        _channels pushBack [count _channels + 1, _name, _number, _number, 0];
    };
} forEach (_line splitString RADIO_LINE_SEP);

_channels
