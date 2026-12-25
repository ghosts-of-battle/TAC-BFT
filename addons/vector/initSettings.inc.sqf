// CBA Settings [ADDON: tacbft_vector]
// The server's values first (global: the server's value goes to every player;
// docs/new/SETTINGS_CONFIG.md), then the player's own.

// --- Server -----------------------------------------------------------------

// THE PART'S SWITCH. Read once the settings are in (XEH_postInit), so a change
// waits for a restart.
[
    QGVAR(on), "CHECKBOX",
    ["Vector marks", "The Vector Designator's marks: the shared target mark and the personal waypoint. Off: the Vector puts nothing on the map."],
    [CAT_PARTS, "Map and messages"],
    true,
    true,
    {},
    true
] call CBA_fnc_addSetting;

// THE SHARED TARGET MARK, read each time one is put down (FUNC(placeTargetMarker)).
[
    QGVAR(markerEnabled), "CHECKBOX",
    ["Shared target mark", "A map mark on the point aimed at with the Vector, for everyone."],
    [CAT_SRV_TOOLS, "Vector marks"],
    true,
    true
] call CBA_fnc_addSetting;

[
    QGVAR(markerType), "LIST",
    ["Target mark shape", "The shared target mark's shape."],
    [CAT_SRV_TOOLS, "Vector marks"],
    [
        ["hd_dot", "hd_objective", "hd_destroy", "hd_warning", "hd_unknown", "mil_dot", "mil_objective", "mil_destroy", "mil_warning", "mil_triangle"],
        ["Dot", "Objective", "Destroy", "Warning", "Unknown", "Dot (military)", "Objective (military)", "Destroy (military)", "Warning (military)", "Triangle (military)"],
        0
    ],
    true
] call CBA_fnc_addSetting;

[
    QGVAR(markerColor), "LIST",
    ["Target mark colour", "The shared target mark's colour."],
    [CAT_SRV_TOOLS, "Vector marks"],
    [
        ["Default", "ColorBlack", "ColorGrey", "ColorRed", "ColorGreen", "ColorBlue", "ColorOrange", "ColorYellow", "ColorWhite"],
        ["Default", "Black", "Grey", "Red", "Green", "Blue", "Orange", "Yellow", "White"],
        0
    ],
    true
] call CBA_fnc_addSetting;

[
    QGVAR(marker3DDuration), "SLIDER",
    ["Name in the world (s)", "Seconds the target mark's name shows in the world. 0: never."],
    [CAT_SRV_TOOLS, "Vector marks"],
    [0, MARKER3D_DURATION_MAX, MARKER3D_DURATION_DEFAULT, 0],
    true
] call CBA_fnc_addSetting;

[
    QGVAR(markerDuration), "SLIDER",
    ["Target mark lasts (s)", "Seconds before the target mark is deleted. 0: it stays."],
    [CAT_SRV_TOOLS, "Vector marks"],
    [0, MARKER_DURATION_MAX, 0, 0],
    true
] call CBA_fnc_addSetting;

// --- Player -----------------------------------------------------------------

// THE PERSONAL WAYPOINT. Its own type and colour rather than the target
// marker's, so the two tell apart at a glance: one is something the section
// was told, the other is a note to yourself.
[
    QGVAR(waypointEnabled), "CHECKBOX",
    ["Enable Vector Personal Waypoint", "Allows dropping a waypoint only you can see on the point aimed at through a [TAC] Vector Designator. One at a time; aiming at it again clears it."],
    [CAT_DRAW, "Vector"],
    true,
    false
] call CBA_fnc_addSetting;

[
    QGVAR(waypointType), "EDITBOX",
    ["Vector Waypoint Type", "Marker type for the personal waypoint. Smaller than the shared target marker - mil_dot is a good default."],
    [CAT_DRAW, "Vector"],
    "mil_dot",
    false
] call CBA_fnc_addSetting;

[
    QGVAR(waypointColor), "EDITBOX",
    ["Vector Waypoint Colour", "Marker colour for the personal waypoint. Something the shared marker is not."],
    [CAT_DRAW, "Vector"],
    "ColorYellow",
    false
] call CBA_fnc_addSetting;
