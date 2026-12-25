#include "script_component.hpp"
/*
 * Author: YonV
 * A channel as the radio board names it: its number and the name the player's
 * radio layout gives it ("2 SQD 1"), else CH and the number.
 *
 * Arguments:
 * 0: Kind, KIND_SR or KIND_LR <STRING>
 * 1: Channel number, 1-based <NUMBER>
 *
 * Return Value:
 * Name <STRING>
 *
 * Example:
 * ["SR", 2] call tacbft_radio_tfar_fnc_channelName
 *
 * Public: No
 */

params [["_kind", KIND_SR, [""]], ["_number", 1, [0]]];

private _planned = [_kind, _number] call EFUNC(common,radioPlanName);
[format [CHANNEL_FORMAT, _number], format [CHANNEL_NAMED, _number, _planned]] select (_planned isNotEqualTo "")
