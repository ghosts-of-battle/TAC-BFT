#include "script_component.hpp"
/*
 * Author: YonV
 * What the player's radio layout calls a channel of a kind of radio
 * (FUNC(radioLayout)).
 *
 * Arguments:
 * 0: Kind - TFAR RADIO_KIND_SR / RADIO_KIND_LR, an ACRE base class <STRING>
 * 1: Channel number, 1-based <NUMBER>
 *
 * Return Value:
 * The name, "" for none <STRING>
 *
 * Example:
 * ["SR", 1] call tacbft_common_fnc_radioPlanName
 *
 * Public: Yes
 */

params [["_kind", "", [""]], ["_number", 0, [0]]];

private _channels = ([_kind] call FUNC(radioPlanEntry)) param [5, []];
private _at = _channels findIf {(_x # 0) isEqualTo _number};
if (_at < 0) exitWith {""};
(_channels # _at) # 1
