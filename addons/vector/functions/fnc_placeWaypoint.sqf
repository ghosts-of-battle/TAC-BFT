#include "script_component.hpp"
/*
 * Author: YonV
 * Drops a personal waypoint on whatever the Vector is looking at.
 *
 * PERSONAL MEANS LOCAL. The target marker is a report - it goes to everybody
 * and it stays. This is a note to yourself: nobody else sees it.
 *
 * ONE AT A TIME. Dropping a second moves the first rather than adding to it,
 * so the key never needs a delete of its own.
 *
 * AIMING AT IT AGAIN CLEARS IT. Within WAYPOINT_TOGGLE_RANGE metres counts as
 * the same place. Pressing with nothing in view clears it too.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Handled <BOOL>
 *
 * Example:
 * call tacbft_vector_fnc_placeWaypoint
 *
 * Public: No
 */

if (!GVAR(waypointEnabled)) exitWith {false};
if (isNull ACE_player || {!alive ACE_player}) exitWith {false};
if !(currentWeapon ACE_player in VECTOR_DESIGNATORS) exitWith {false};

private _marker = QGVAR(waypoint);
private _existing = markerShape _marker isNotEqualTo "";

([] call FUNC(vectorTarget)) params ["_posASL", "_range"];

if (_posASL isEqualTo []) exitWith {
    if (_existing) then {
        deleteMarkerLocal _marker;
        ["Vector", "Waypoint cleared.", VECTOR_NOTE_CLEARED] call EFUNC(notify,notify);
    } else {
        ["Vector", "No target.", VECTOR_NOTE_FAIL] call EFUNC(notify,notify);
    };
    true
};

private _at = ASLToAGL _posASL;

// The same place again is the toggle - see the note above.
if (_existing && {(getMarkerPos _marker) distance2D _at < WAYPOINT_TOGGLE_RANGE}) exitWith {
    deleteMarkerLocal _marker;
    ["Vector", "Waypoint cleared.", VECTOR_NOTE_CLEARED] call EFUNC(notify,notify);
    true
};

if (_existing) then {
    _marker setMarkerPosLocal _at;
} else {
    createMarkerLocal [_marker, _at];
};

_marker setMarkerTypeLocal GVAR(waypointType);
_marker setMarkerColorLocal GVAR(waypointColor);

// Range and bearing, so the waypoint can be called out by voice.
private _bearing = [round (ACE_player getDir _at), BEARING_DIGITS] call CBA_fnc_formatNumber;
_marker setMarkerTextLocal format ["WP %1m / %2", _range, _bearing];

["Vector", format ["Waypoint: %1 m, bearing %2", _range, _bearing], VECTOR_NOTE_OK] call EFUNC(notify,notify);

true
