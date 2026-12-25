// CBA Settings [ADDON: tacbft_maptools]
// The server's values first (global: the server's value goes to every player;
// docs/new/SETTINGS_CONFIG.md), then the player's own.

// --- Server -----------------------------------------------------------------

// THE PART'S SWITCH. Read once the settings are in (XEH_postInit), so a change
// waits for a restart.
[
    QGVAR(on), "CHECKBOX",
    ["Map tools", "MAP TOOLS: ruler, protractor, rings, viewshed and route. Off: no map tools."],
    [CAT_PARTS, "Map and messages"],
    true,
    true,
    {},
    true
] call CBA_fnc_addSetting;

// Read each time a viewshed is worked out (FUNC(viewshedStart)).
[
    QGVAR(viewshedRadius), "SLIDER",
    ["VIEWSHED reach (m)", "How far VIEWSHED looks out from the point."],
    [CAT_SRV_TOOLS, "Map tools"],
    [VS_RADIUS_MIN, VS_RADIUS_MAX, VS_RADIUS_DEFAULT, 0],
    true
] call CBA_fnc_addSetting;

[
    QGVAR(viewshedCell), "SLIDER",
    ["VIEWSHED cell (m)", "Metres across one VIEWSHED cell. Smaller is finer and slower."],
    [CAT_SRV_TUNE, "Other"],
    [VS_CELL_MIN, VS_CELL_MAX, VS_CELL_DEFAULT, 0],
    true
] call CBA_fnc_addSetting;

// --- Player -----------------------------------------------------------------

[
    QGVAR(angleUnit), "LIST",
    ["Bearing units", "How the ruler, protractor and route give a bearing."],
    [CAT_DRAW, "Map tools"],
    [["deg", "mil", "both"], ["Degrees", "Mils", "Both"], 2],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(gridSecond), "LIST",
    ["Second grid", "READ GRID's second line: latitude and longitude, or MGRS, from the terrain's geo point. Not every terrain has one."],
    [CAT_DRAW, "Map tools"],
    [[GEO_NONE, GEO_LATLONG, GEO_MGRS], ["None", "Lat / long", "MGRS"], 0],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(ringStep), "SLIDER",
    ["Range ring spacing", "Metres between the RINGS tool's rings."],
    [CAT_DRAW, "Map tools"],
    [RING_STEP_MIN, RING_STEP_MAX, RING_STEP_DEFAULT, 0],
    false
] call CBA_fnc_addSetting;

[
    QGVAR(ringCount), "SLIDER",
    ["Range rings", "How many rings the RINGS tool draws."],
    [CAT_DRAW, "Map tools"],
    [RING_COUNT_MIN, RING_COUNT_MAX, RING_COUNT_DEFAULT, 0],
    false
] call CBA_fnc_addSetting;
