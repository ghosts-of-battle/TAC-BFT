#include "script_component.hpp"
/*
 * Author: YonV
 * Saves a radio setup in the player's profile, or deletes it. A name already
 * used is overwritten. At most RADIO_SETUPS_MAX are kept, LAST not counted.
 *
 * Arguments:
 * 0: Setup name <STRING>
 * 1: Snapshot, [] to delete the setup <ARRAY>
 *
 * Return Value:
 * Saved or deleted <BOOL>
 *
 * Example:
 * ["RECON", _snapshot] call tacbft_tacpad_fnc_radioSetupSet
 *
 * Public: No
 */

params [["_name", "", [""]], ["_snapshot", [], [[]]]];

private _store = GVAR(radioSpec) getOrDefault ["store", ""];
if (_store isEqualTo "" || _name isEqualTo "") exitWith {false};

private _setups = [] call FUNC(radioSetups);
if (_snapshot isEqualTo []) then {
    _setups deleteAt _name;
} else {
    private _kept = (keys _setups) - [RADIO_SETUP_LAST, _name];
    if (_name isNotEqualTo RADIO_SETUP_LAST && {count _kept >= RADIO_SETUPS_MAX}) exitWith {
        [GVAR(radioSpec) get "title", format [RADIO_SETUPS_FULL, RADIO_SETUPS_MAX]] call EFUNC(notify,notify);
        _store = "";
    };
    _setups set [_name, _snapshot];
};
if (_store isEqualTo "") exitWith {false};

profileNamespace setVariable [_store, _setups];
saveProfileNamespace;
true
