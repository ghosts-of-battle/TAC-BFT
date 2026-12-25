#include "script_component.hpp"
/*
 * Author: YonV
 * The player's layout's entry for a kind of radio (FUNC(radioLayout)). An ACRE
 * entry's type may be the base class (ACRE_PRC152) or its short name (152).
 *
 * Arguments:
 * 0: Kind - TFAR RADIO_KIND_SR / RADIO_KIND_LR, an ACRE base class <STRING>
 *
 * Return Value:
 * [kind, channel, additional, ear, volume, channels] (FUNC(radioPlan)), [] for none <ARRAY>
 *
 * Example:
 * ["ACRE_PRC152"] call tacbft_common_fnc_radioPlanEntry
 *
 * Public: Yes
 */

params [["_kind", "", [""]]];

private _radios = ([] call FUNC(radioLayout)) param [2, []];
private _short = [_kind] call FUNC(radioShort);
private _at = _radios findIf {(_x # 0) in [toUpper _kind, _short]};
if (_at < 0) exitWith {[]};
_radios # _at
