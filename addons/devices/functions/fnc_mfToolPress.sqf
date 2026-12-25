#include "script_component.hpp"
/*
 * Author: YonV
 * Opens a map tool, from its F key (FUNC(softKey)): a tool with a pane opens it,
 * or closes it when it is the one open; any other runs. MORE opens nothing: it
 * turns the F keys to their next page (FUNC(keyPage)).
 *
 * Arguments:
 * 0: The tablet dialog <DISPLAY>
 * 1: Tool id <STRING>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_display, "draw"] call tacbft_devices_fnc_mfToolPress
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]], ["_id", "", [""]]];

if (isNull _display) exitWith {};
if (_id isEqualTo MF_TOOL_MORE) exitWith {[true] call FUNC(keyPage)};
if !(_id in GVAR(mfTools)) exitWith {};
if (((GVAR(mfTools) get _id) # 3) isNotEqualTo {}) exitWith {
    private _opens = (_display getVariable [QGVAR(mfFlyout), ""]) isNotEqualTo _id;
    [_display, ["", _id] select _opens] call FUNC(mfFlyout);
    if (_opens) then {[_display, _id] call FUNC(tipShow)};
};
// A tool that runs closes whatever pane was open.
[_display, ""] call FUNC(mfFlyout);
[_display] call ((GVAR(mfTools) get _id) # 2);
