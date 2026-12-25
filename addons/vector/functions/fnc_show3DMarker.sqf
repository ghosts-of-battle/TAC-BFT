#include "script_component.hpp"
/*
 * Author: YonV
 * Shows an in-world (3D) marker name at a Vector target position for
 * GVAR(marker3DDuration) seconds. Sent to every client by the server
 * (FUNC(srvMarker3D)) by remoteExec and taken only from it (review R1).
 *
 * Arguments:
 * 0: Target position ASL <ARRAY>
 * 1: Marker text <STRING>
 * 2: Marker colour config name <STRING> (default: "Default")
 *
 * Return Value:
 * None
 *
 * Example:
 * [[1000, 2000, 30], "YonV (750m)", "ColorRed"] remoteExecCall ["tacbft_vector_fnc_show3DMarker", 0]
 *
 * Public: No
 */

params [["_posASL", [], [[]], 3], ["_text", "", [""]], ["_colorName", "Default", [""]]];

if (!hasInterface) exitWith {};
if !([] call EFUNC(common,fromServer)) exitWith {
    WARNING_1("show3DMarker: refused - not from the server (machine %1)",remoteExecutedOwner);
};
if (_posASL isEqualTo []) exitWith {};
if (GVAR(marker3DDuration) <= 0) exitWith {};

private _color = getArray (configFile >> "CfgMarkerColors" >> _colorName >> "color");
_color = _color apply {
    if (_x isEqualType "") then {parseNumber _x} else {_x}
};
if (count _color != 4) then {
    _color = [1, 1, 1, 1];
};

private _posAGL = (ASLToAGL _posASL) vectorAdd [0, 0, MARKER3D_LIFT];
GVAR(marker3DQueue) pushBack [_posAGL, _text, _color, CBA_missionTime + GVAR(marker3DDuration)];

// One shared Draw3D handler, added on the first 3D marker.
if (isNil QGVAR(marker3DDrawEH)) then {
    GVAR(marker3DDrawEH) = addMissionEventHandler ["Draw3D", {
        if (GVAR(marker3DQueue) isEqualTo []) exitWith {};

        private _now = CBA_missionTime;
        GVAR(marker3DQueue) = GVAR(marker3DQueue) select {_now < (_x select 3)};

        {
            _x params ["_posAGL", "_text", "_color"];
            drawIcon3D [MARKER3D_ICON, _color, _posAGL, MARKER3D_ICON_SIZE, MARKER3D_ICON_SIZE, 0, _text, MARKER3D_SHADOW, MARKER3D_TEXT_SIZE, MARKER3D_FONT];
        } forEach GVAR(marker3DQueue);
    }];
};
