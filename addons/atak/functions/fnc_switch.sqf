#include "script_component.hpp"
/*
 * Author: YonV
 * Picks the device that is up for a player carrying an ATAK and a battle
 * management device, kept in his own CBA setting: the Switch device key, ACE
 * self-interaction and the ATAK's SETTINGS. An open full screen or tablet
 * closes, so the pick shows at once.
 *
 * Arguments:
 * 0: PICK_ATAK, PICK_BMS, or "" to swap <STRING> (optional, default "")
 *
 * Return Value:
 * Switched <BOOL>
 *
 * Example:
 * [] call tacbft_atak_fnc_switch
 * ["atak"] call tacbft_atak_fnc_switch
 *
 * Public: Yes
 */

params [["_to", "", [""]]];

if (([] call FUNC(carried)) isEqualTo "" || {!([] call FUNC(bmsCarried))}) exitWith {
    [NOTE_TITLE, SWITCH_NOTE_NEED] call EFUNC(notify,notify);
    false
};
if (_to isEqualTo "") then {
    _to = [PICK_ATAK, PICK_BMS] select (PICK_NOW isEqualTo PICK_ATAK);
};
if (_to isEqualTo PICK_NOW) exitWith {false};

[PICK_SETTING, _to] call FUNC(setting);
if (_to isNotEqualTo PICK_NOW) exitWith {false};
closeDialog 0;
[NOTE_TITLE, [SWITCH_NOTE_BMS, SWITCH_NOTE_ATAK] select (_to isEqualTo PICK_ATAK)] call EFUNC(notify,notify);
[] call FUNC(walkTick);
[] call EFUNC(devices,overlayTick);
true
