#include "script_component.hpp"
/*
 * Author: YonV
 * Takes a picture with the phone or the ATAK and saves it to the player's own
 * disk (user, 2026-12-24: "I would like pictures to be able to save to disk";
 * sending them in game is not possible, so they are not sent). The walking
 * views are hidden first (GVAR(pictureTaking), one of GVAR(overlayHiders)),
 * so the picture is the world, then come back.
 *
 * The engine's `screenshot` writes the file; where it lands and its limits are
 * the engine's (not checked in game).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Started <BOOL>
 *
 * Example:
 * [] call tacbft_devices_fnc_picture
 *
 * Public: No
 */

if (!hasInterface || GVAR(pictureTaking) || {!alive player}) exitWith {false};
if (!GVAR(savePictures)) exitWith {
    [PICTURE_TITLE, PICTURE_OFF] call EFUNC(notify,notify);
    false
};
private _camera = (PICTURE_ITEMS findIf {[_x] call FUNC(carries)}) >= 0
    || {!isNil QEFUNC(atak,carried) && {([] call EFUNC(atak,carried)) isNotEqualTo ""}};
if (!_camera) exitWith {
    [PICTURE_TITLE, PICTURE_NONE] call EFUNC(notify,notify);
    false
};

GVAR(pictureTaking) = true;
// Past one walking-view tick, so both views are down before the shot.
[{
    private _t = systemTime apply {[_x, 2] call CBA_fnc_formatNumber};
    private _name = format [PICTURE_NAME, (_t select [0, 3]) joinString "", (_t select [3, 3]) joinString ""];
    screenshot _name;
    GVAR(pictureTaking) = false;
    [PICTURE_TITLE, format [PICTURE_SAVED, _name]] call EFUNC(notify,notify);
}, [], PICTURE_HIDE_WAIT] call CBA_fnc_waitAndExecute;
true
