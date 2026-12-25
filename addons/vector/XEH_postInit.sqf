#include "script_component.hpp"

if (!hasInterface) exitWith {};

// THE PART'S SWITCH (the server's CBA setting tacbft_vector_on), read once the settings are in.
[{
    if (!GVAR(on)) exitWith {INFO("vector: off (setting tacbft_vector_on)")};

    // The 3D marker comes from the server by remoteExec (FUNC(srvMarker3D),
    // FUNC(show3DMarker)) - no CBA event (review R1).
    [
        TACBFT_CATEGORY,
        QGVAR(placeTargetMarker),
        ["Vector: Place Target Marker", "Places a map marker on the point aimed at through a [TAC] Vector Designator."],
        {call FUNC(placeTargetMarker)},
        {},
        [KEY_M, [true, true, false]]
    ] call CBA_fnc_addKeybind;

    // THE PERSONAL WAYPOINT - the target marker's gesture with a different
    // audience: one goes to the section, one stays with you.
    [
        TACBFT_CATEGORY,
        QGVAR(placeWaypoint),
        ["Vector: Place Personal Waypoint", "Drops a waypoint only you can see on the point aimed at through a [TAC] Vector Designator. One at a time; aim at it again to clear it."],
        {call FUNC(placeWaypoint)},
        {},
        [KEY_T, [true, true, false]]
    ] call CBA_fnc_addKeybind;
}] call EFUNC(common,runAfterSettingsInit);
