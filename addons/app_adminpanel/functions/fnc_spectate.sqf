#include "script_component.hpp"
/*
 * Author: YonV
 * The game's spectator for you, the panel closed under it. ESC leaves it.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_app_adminpanel_fnc_spectate
 *
 * Public: No
 */

if (!alive player) exitWith {[NOTE_TITLE, "Not while you are dead.", RGBA_BAD] call EFUNC(notify,notify)};
[] call EFUNC(tacpad,appClose);
[{
    ["Initialize", [player, [], true]] call BIS_fnc_EGSpectator;
    [{!isNull findDisplay IDD_SPECTATOR}, {
        (findDisplay IDD_SPECTATOR) displayAddEventHandler ["KeyDown", {
            params ["", "_key"];
            if (_key isNotEqualTo KEY_ESCAPE) exitWith {false};
            ["Terminate"] call BIS_fnc_EGSpectator;
            true
        }];
    }, [], SPECTATOR_WAIT] call CBA_fnc_waitUntilAndExecute;
}] call CBA_fnc_execNextFrame;
