#include "script_component.hpp"
/*
 * Author: YonV
 * Slides a panel in from the right where it stands: it starts SLIDE_SHIFT_K of
 * its width to the right, faded, and arrives in SLIDE_TIME seconds.
 *
 * Arguments:
 * 0: The panel's group <CONTROL>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_group] call tacbft_atak_fnc_slideIn
 *
 * Public: No
 */

params [["_group", controlNull, [controlNull]]];

if (isNull _group) exitWith {};
private _to = ctrlPosition _group;
_to params ["_x0", "_y0", "_w", "_h"];
// On a panel's screen the pane is under the map (FUNC(paneRect)): up from below.
private _shiftX = [SLIDE_SHIFT_K * _w, 0] select GVAR(bmsPortrait);
private _shiftY = [0, SLIDE_SHIFT_K * _h] select GVAR(bmsPortrait);
_group ctrlSetPosition [_x0 + _shiftX, _y0 + _shiftY, _w, _h];
_group ctrlSetFade 1;
_group ctrlCommit 0;
_group ctrlSetPosition _to;
_group ctrlSetFade 0;
_group ctrlCommit SLIDE_TIME;
