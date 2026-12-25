#include "script_component.hpp"
/*
 * Author: YonV
 * Puts a saved setup on the radios the player carries, and says how many took
 * it. From the board's SETUP LOAD and the ACE self menu. Every player may
 * load his own (user, 2026-12-22: "change it so a player can make their own
 * setups"); typing a frequency stays the admins' (EFUNC(common,canSetRadio)).
 *
 * Arguments:
 * 0: Setup name <STRING>
 * 1: Part of it, one of the spec's "parts" <STRING>
 *
 * Return Value:
 * Radios set <NUMBER>
 *
 * Example:
 * ["RECON", "all"] call tacbft_tacpad_fnc_radioSetupLoad
 *
 * Public: No
 */

params [["_name", "", [""]], ["_part", RADIO_PART_ALL, [""]]];

private _snapshot = ([] call FUNC(radioSetups)) getOrDefault [_name, []];
if (_snapshot isEqualTo []) exitWith {0};

private _count = [_snapshot, _part] call (GVAR(radioSpec) get "restore");
private _text = [format [RADIO_SETUP_LOADED, _name, _count], format [RADIO_SETUP_NO_MATCH, _name]] select (_count isEqualTo 0);
[GVAR(radioSpec) get "title", _text] call EFUNC(notify,notify);
_count
