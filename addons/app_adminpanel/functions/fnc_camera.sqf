#include "script_component.hpp"
/*
 * Author: YonV
 * Points the FIND tab's camera at him, making it the first time: a scripted
 * camera rendering into CAM_NAME, moved every frame - from his eyes in 1ST
 * PERSON, from behind and above in 3RD - with NVG on or off. It stops with the
 * tab (FUNC(cameraStop)).
 *
 * Arguments:
 * 0: Who it watches <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_target] call tacbft_app_adminpanel_fnc_camera
 *
 * Public: No
 */

params [["_target", objNull, [objNull]]];

if (isNull _target) exitWith {};
if (isNull GVAR(cam)) then {
    GVAR(cam) = "camera" camCreate (getPosATL _target);
    GVAR(cam) camSetFov CAM_FOV;
};
// Every draw makes a new picture, so the camera is pointed at it again each
// time, as cTab does (user, 2026-12-20: "the video view did not work on find").
GVAR(cam) cameraEffect ["INTERNAL", "BACK", CAM_NAME];
GVAR(camOf) = _target;
CAM_NAME setPiPEffect [[0, 1] select GVAR(camNvg)];

if (GVAR(camPFH) >= 0) exitWith {};
GVAR(camPFH) = [{
    params ["", "_handle"];
    private _shown = [APP_ID] call EFUNC(tacpad,appAlive)
        && {(uiNamespace getVariable [QGVAR(page), ""]) isEqualTo ""}
        && {(uiNamespace getVariable [QGVAR(rightTab), "actions"]) isEqualTo "find"};
    if (!_shown || {isNull GVAR(camOf)}) exitWith {[] call FUNC(cameraStop)};

    private _t = GVAR(camOf);
    private _cam = GVAR(cam);
    if (GVAR(camFirst) && {_t isKindOf "CAManBase"}) then {
        private _eye = eyePos _t;
        private _dir = eyeDirection _t;
        _cam camSetPos (ASLToAGL (_eye vectorAdd (_dir vectorMultiply CAM_EYE_AHEAD)));
        _cam camSetTarget (ASLToAGL (_eye vectorAdd (_dir vectorMultiply CAM_LOOK)));
    } else {
        private _v = vehicle _t;
        private _size = ((boundingBoxReal _v) # 2) max 1;
        _cam camSetPos (_v modelToWorldVisual [0, CAM_BACK * _size, CAM_UP * _size]);
        _cam camSetTarget _v;
    };
    _cam camCommit 0;
}, 0, []] call CBA_fnc_addPerFrameHandler;
