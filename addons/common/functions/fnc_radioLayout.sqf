#include "script_component.hpp"
/*
 * Author: YonV
 * The radio layout this player has (FUNC(radioPlan)): the presave he
 * applied on the RADIO app (FUNC(radioLayoutPick)), else the one the mission
 * maker gave his unit or group (FUNC(radioPresaveSet)), else the default
 * (RADIO_BASE_ID, the first entry).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * [id, name, radios], [] with no set-up <ARRAY>
 *
 * Example:
 * ([] call tacbft_common_fnc_radioLayout) params ["_id", "_name", "_radios"]
 *
 * Public: Yes
 */

private _layouts = [] call FUNC(radioPlan);
if (_layouts isEqualTo []) exitWith {[]};
private _id = GVAR(radioLayoutId);
if (_id isEqualTo "") then {
    private _unit = call CBA_fnc_currentUnit;
    _id = _unit getVariable [QGVAR(radioPresave), (group _unit) getVariable [QGVAR(radioPresave), RADIO_BASE_ID]];
};
// Class names are not case sensitive, nor is == on strings.
private _at = _layouts findIf {(_x # 0) == _id};
_layouts select (_at max 0)
