#include "script_component.hpp"
/*
 * Author: YonV
 * Turns following on or off: on puts you in the middle of the tablet's map and
 * keeps you there (FUNC(mfFollow)), off leaves the map where it is. Kept in the
 * profile; the crosshair at the map's top left is redrawn.
 *
 * Arguments:
 * 0: Follow <BOOL>
 *
 * Return Value:
 * None
 *
 * Example:
 * [true] call tacbft_devices_fnc_mfFollowSet
 *
 * Public: No
 */

params [["_on", true, [false]]];

profileNamespace setVariable [MF_FOLLOW_PROFILE, _on];
private _display = uiNamespace getVariable [QGVAR(display), displayNull];
if (isNull _display) exitWith {};
if (_on) then {
    private _map = _display displayCtrl IDC_TABLET_MAP;
    private _at = getPosASL (call CBA_fnc_currentUnit);
    _map ctrlMapAnimAdd [0, ctrlMapScale _map, _at];
    ctrlMapAnimCommit _map;
    _display setVariable [QGVAR(mfFollowAt), _at];
};
[_display] call FUNC(mfTop);
