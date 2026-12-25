#include "script_component.hpp"
/*
 * Author: YonV
 * Starts using a rack radio of the player's seat that ACRE does not list as
 * his yet (FUNC(acreSeatRacks)), so it can be set.
 *
 * Arguments:
 * 0: Radio id <STRING>
 *
 * Return Value:
 * The radio is the player's now <BOOL>
 *
 * Example:
 * ["ACRE_PRC117F_ID_1"] call tacbft_common_fnc_acreUseRack
 *
 * Public: No
 */

params [["_radio", "", [""]]];

if (_radio in ([] call acre_api_fnc_getCurrentRadioList)) exitWith {true};
if !(_radio in ([] call FUNC(acreSeatRacks))) exitWith {false};
private _unit = call CBA_fnc_currentUnit;
[objectParent _unit, _unit, _radio] call acre_sys_rack_fnc_startUsingMountedRadio;
true
