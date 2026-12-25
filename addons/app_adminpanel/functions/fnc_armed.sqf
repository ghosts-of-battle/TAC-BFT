#include "script_component.hpp"
/*
 * Author: YonV
 * A press that needs a second one (BAN, KICK, END MISSION, HIS GROUP): the
 * first press arms it and says so, a second within a few seconds goes.
 *
 * Arguments:
 * 0: What is being pressed <STRING>
 * 1: Only ask whether it is armed now <BOOL> (optional, default false)
 *
 * Return Value:
 * Go ahead (or, asking, armed now) <BOOL>
 *
 * Example:
 * if !(["ban"] call tacbft_app_adminpanel_fnc_armed) exitWith {}
 *
 * Public: No
 */

params [["_key", "", [""]], ["_ask", false, [false]]];

GVAR(armed) params ["_was", "_at"];
private _live = _was isEqualTo _key && {(CBA_missionTime - _at) <= ARM_SECS};
if (_ask) exitWith {_live};
if (_live) exitWith {
    GVAR(armed) = ["", -1];
    true
};
GVAR(armed) = [_key, CBA_missionTime];
[NOTE_TITLE, "Press it again to go ahead.", RGBA_FAIR] call EFUNC(notify,notify);
[] call FUNC(redraw);
false
