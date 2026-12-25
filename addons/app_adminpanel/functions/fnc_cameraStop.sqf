#include "script_component.hpp"
/*
 * Author: YonV
 * Stops and destroys the FIND tab's camera.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_app_adminpanel_fnc_cameraStop
 *
 * Public: No
 */

if (GVAR(camPFH) >= 0) then {
    [GVAR(camPFH)] call CBA_fnc_removePerFrameHandler;
    GVAR(camPFH) = -1;
};
if (!isNull GVAR(cam)) then {
    GVAR(cam) cameraEffect ["TERMINATE", "BACK", CAM_NAME];
    camDestroy GVAR(cam);
    GVAR(cam) = objNull;
};
