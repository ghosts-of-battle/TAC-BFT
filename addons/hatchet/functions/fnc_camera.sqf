#include "script_component.hpp"
/*
 * Author: YonV
 * Points the H-60's camera at a place. Only for the one who has the camera: it is
 * never taken from the other pilot.
 *
 * Arguments:
 * 0: Position <ARRAY>
 *
 * Return Value:
 * Pointed <BOOL>
 *
 * Example:
 * [[3400, 12700, 0]] call tacbft_hatchet_fnc_camera
 *
 * Public: No
 */

params [["_pos", [], [[]]]];

private _vehicle = [] call FUNC(aircraft);
if (isNull _vehicle || {count _pos < 2}) exitWith {false};
if !(missionNamespace getVariable [GVAR(prefix) + VAR_CAMERA, false]) exitWith {
    [NOTE_TITLE, "You do not have the camera."] call EFUNC(notify,notify);
    false
};

private _target = [_pos # 0, _pos # 1, getTerrainHeightASL _pos];
_vehicle setPilotCameraTarget _target;
[FN_CAMERA, [getPilotCameraDirection _vehicle, _target]] call FUNC(run);
true
