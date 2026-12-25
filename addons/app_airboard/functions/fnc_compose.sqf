#include "script_component.hpp"
/*
 * Author: YonV
 * MESSAGE and TASK: writes to the picked aircraft's crew, free text or a card of
 * the player's choice.
 *
 * Arguments:
 * 0: Pick a card <BOOL>
 *
 * Return Value:
 * Opened <BOOL>
 *
 * Example:
 * [true] call tacbft_app_airboard_fnc_compose
 *
 * Public: No
 */

params [["_card", false, [false]]];

private _lead = [GVAR(picked)] call EFUNC(flight,crewLead);
if (isNull _lead) exitWith {false};
["", [TEXT_CARD, ""] select _card, _card, format ["G:%1", groupId group _lead]] call EFUNC(tacpad,composeOpen)
