#include "script_component.hpp"
/*
 * Author: YonV
 * The player applies a presave (or the default) on the RADIO app (user, 2026-12-20:
 * "the presaves they can apply in game via the tablet"). His radios are set from it at
 * the plan's next look (FUNC(radioPlanRun): the layout is part of its stamp). It
 * comes before the one the mission maker gave (FUNC(radioPresaveSet)).
 *
 * Arguments:
 * 0: Presave class name, or "default" (FUNC(radioPlan)) <STRING>
 *
 * Return Value:
 * Picked <BOOL>
 *
 * Example:
 * ["command"] call tacbft_common_fnc_radioLayoutPick
 *
 * Public: Yes
 */

params [["_id", "", [""]]];

private _layout = ([] call FUNC(radioPlan)) select {(_x # 0) == _id};
if (_layout isEqualTo []) exitWith {false};
GVAR(radioLayoutId) = _id;
// The same one again sets the radios again.
GVAR(radioLayoutStamp) = GVAR(radioLayoutStamp) + 1;
[RADIO_LAYOUT_TITLE, format [RADIO_LAYOUT_SET, (_layout # 0) # 1]] call EFUNC(notify,notify);
true
