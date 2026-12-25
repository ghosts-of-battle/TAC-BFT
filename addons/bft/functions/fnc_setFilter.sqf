#include "script_component.hpp"
/*
 * Author: YonV
 * Sets one of SETTINGS > BFT's filters and keeps it in the profile. The map
 * picks it up on the next track tick.
 *
 * Arguments:
 * 0: Filter <STRING>
 * 1: Value <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["friendly", 1] call tacbft_bft_fnc_setFilter
 *
 * Public: Yes
 */

params [["_key", "", [""]], ["_value", 0, [0]]];

if (_key isEqualTo "") exitWith {};
GVAR(filters) set [_key, _value];
profileNamespace setVariable [PROFILE_FILTERS, GVAR(filters)];
saveProfileNamespace;
[CBA_missionTime] call FUNC(drawPrepare);
