#include "script_component.hpp"
/*
 * Author: YonV
 * Keeps you in the middle of the tablet's map while the crosshair is lit, each frame while
 * the tablet is open. A map the player moved since the last frame - its middle
 * off where it was left, at the same zoom - lets go; a zoom does not. Stops itself when the dialog is gone.
 *
 * Arguments (per-frame handler):
 * 0: The tablet dialog <DISPLAY>
 * 1: Handle <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [FUNC(mfFollow), 0, _display] call CBA_fnc_addPerFrameHandler
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]], ["_handle", -1, [0]]];

if (isNull _display) exitWith {[_handle] call CBA_fnc_removePerFrameHandler};
if !(profileNamespace getVariable [MF_FOLLOW_PROFILE, true]) exitWith {};

// ONLY WHEN YOU MOVED (user, 2026-12-24, the ATAK: "I can't move the map ...
// Scroll wheel should also zoom"): centred every frame, a drag was undone a
// few pixels at a time and the wheel's zoom before it ran. A left drag lets
// go of FOLLOW (tacbft_tacpad_fnc_mapDragBreak, FUNC(onLoad)).
private _map = _display displayCtrl IDC_TABLET_MAP;
private _at = getPosASL (call CBA_fnc_currentUnit);
private _was = _display getVariable [QGVAR(mfFollowAt), []];
if (_was isNotEqualTo [] && {(_was distance2D _at) < MF_FOLLOW_MOVE_M}) exitWith {};
_map ctrlMapAnimAdd [0, ctrlMapScale _map, _at];
ctrlMapAnimCommit _map;
_display setVariable [QGVAR(mfFollowAt), _at];
