#include "script_component.hpp"
/*
 * Author: YonV
 * The mission maker's line (user, 2026-12-20: "an init line a mission maker can
 * use to set the saved preset"): the presave (the mission's tac\bft\radio.hpp,
 * class Presaves, by its name) a unit's or a group's radios get in place of
 * the default. Put in the player's init field in the editor (kept through a
 * respawn, common XEH_postInit), a group's init, or initPlayerLocal.sqf
 * with player. A presave the player applies on the RADIO app comes first
 * (FUNC(radioLayout)). The name is not case sensitive.
 *
 * The name is checked once the settings are in: a name no presave has is
 * named in the RPT.
 *
 * Arguments:
 * 0: Unit or group <OBJECT, GROUP>
 * 1: Presave name <STRING>
 *
 * Return Value:
 * Set <BOOL>
 *
 * Example:
 * [this, "SQUAD 1"] call tacbft_common_fnc_radioPresaveSet
 * [group this, "SQUAD 1"] call tacbft_common_fnc_radioPresaveSet
 *
 * Public: Yes
 */

params [["_target", objNull, [objNull, grpNull]], ["_id", "", [""]]];

if (isNull _target) exitWith {false};
_id = trim _id;
_target setVariable [QGVAR(radioPresave), _id];
// The set-up is read only with its radio mod loaded; then the name is checked.
[{
    params ["_id"];
    private _layouts = [] call FUNC(radioPlan);
    if (_layouts isNotEqualTo [] && {_layouts findIf {(_x # 0) == _id} < 0}) then {
        WARNING_1(RADIO_LAYOUT_UNKNOWN,_id);
    };
}, [_id]] call FUNC(runAfterSettingsInit);
true
