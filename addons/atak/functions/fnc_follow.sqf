#include "script_component.hpp"
/*
 * Author: YonV
 * The ATAK map's Draw handler that keeps you in the middle. The walking view
 * always, at the player's WALKING ZOOM. The full screen while FOLLOW is on
 * (it opens on; CENTRE ON ME turns it on again), only when you moved; a
 * left drag of the map lets go, as on the tablet (tacbft_devices_fnc_mfFollow).
 *
 * Arguments:
 * 0: The map <CONTROL>
 *
 * Return Value:
 * None
 *
 * Example:
 * _map ctrlAddEventHandler ["Draw", {_this call tacbft_atak_fnc_follow}]
 *
 * Public: No
 */

params [["_map", controlNull, [controlNull]]];

private _display = ctrlParent _map;
private _unit = call CBA_fnc_currentUnit;
if (isNull _display || {isNull _unit}) exitWith {};

if (_display getVariable [QGVAR(walking), false]) exitWith {
    ctrlMapAnimClear _map;
    _map ctrlMapAnimAdd [0, ZOOM_NOW, getPosVisual _unit];
    ctrlMapAnimCommit _map;
};

// ONLY WHEN YOU MOVED (user, 2026-12-24: "when I open the ATAC, I can't move
// the map ... Scroll wheel should also zoom"): centred every frame, it undid a
// drag a few pixels at a time and the wheel's zoom before it ran. A drag lets
// go of FOLLOW itself (tacbft_tacpad_fnc_mapDragBreak).
if !(_display getVariable [QGVAR(follow), true]) exitWith {};
private _at = getPosASL _unit;
private _was = _display getVariable [QGVAR(followAt), []];
if (_was isNotEqualTo [] && {(_was distance2D _at) < FOLLOW_MOVE_M}) exitWith {};
_map ctrlMapAnimAdd [0, ctrlMapScale _map, _at];
ctrlMapAnimCommit _map;
_display setVariable [QGVAR(followAt), _at];
