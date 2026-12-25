#include "script_component.hpp"
/*
 * Author: YonV
 * The player's saved radio setups for the loaded voice mod, from his profile.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Setup name -> snapshot <HASHMAP>
 *
 * Example:
 * [] call tacbft_tacpad_fnc_radioSetups
 *
 * Public: No
 */

private _store = GVAR(radioSpec) getOrDefault ["store", ""];
if (_store isEqualTo "") exitWith {createHashMap};
private _setups = profileNamespace getVariable [_store, createHashMap];
[createHashMap, _setups] select (_setups isEqualType createHashMap)
