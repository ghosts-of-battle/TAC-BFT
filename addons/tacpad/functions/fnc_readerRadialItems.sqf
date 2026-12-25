#include "script_component.hpp"
/*
 * Author: YonV
 * MSG's radial item (docs/new/PLAN_ATAK_STYLE.md step 17): MSG ABOUT on a
 * mark, a unit or a point, with choices beside it (tacbft_tacpad_fnc_radialSub):
 * the RADIAL_MSG_CARDS cards for the player's seat (FUNC(radialSeat)) - on the
 * ground CALL FOR FIRE, CAS, LZ, CASEVAC; aircrew SALUTE, BDA, CHECK-IN - with their
 * location on what was pressed; MESSAGE, a new message with its MAP PIN there
 * (GVAR(composePin)); OTHER CARD, the card picker on the point. All open in
 * the reader (FUNC(readerRadialSend)). Only with messaging loaded.
 *
 * Arguments:
 * 0: Context, from FUNC(radialContext) <HASHMAP>
 *
 * Return Value:
 * Items [[label, code, enabled, danger, icon, choices], ...] <ARRAY>
 *
 * Example:
 * [_context] call tacbft_tacpad_fnc_readerRadialItems
 *
 * Public: No
 */

params [["_context", createHashMap, [createHashMap]]];

if (isNil QEFUNC(messaging,submit)) exitWith {[]};
// ITS CHOICES (user, 2026-12-24: "mousing over that button should open up into
// a couple of choices that are relevant. Call for Fire, CAS, LZ"): the seat's
// RADIAL_MSG_CARDS the deck has, by their own titles, then the plain message,
// then the card picker - all on what was pressed (FUNC(readerRadialSend)).
private _choices = [];
{
    private _card = [_x] call EFUNC(messaging,template);
    if (_card isEqualTo createHashMap) then {continue};
    _choices pushBack [toUpper (_card getOrDefault ["title", _x]), compile format ["params ['_context']; [_context, %1] call %2", str _x, QFUNC(readerRadialSend)], true];
} forEach ((createHashMapFromArray RADIAL_MSG_CARDS) getOrDefault [[] call FUNC(radialSeat), []]);
_choices pushBack [RADIAL_MSG_PLAIN, {
    params ["_context"];
    [_context] call FUNC(readerRadialSend);
}, true];
_choices pushBack [RADIAL_MSG_OTHER, {
    params ["_context"];
    [_context, "", true] call FUNC(readerRadialSend);
}, true];
// Its own press is the plain message, should a host run it without the list.
[[READER_MSG_ABOUT, {
    params ["_context"];
    [_context] call FUNC(readerRadialSend);
}, true, false, "", _choices]]
