#include "script_component.hpp"

ADDON = false;
LOG(MSG_INIT);

PREP_RECOMPILE_START;
#include "XEH_PREP.hpp"
PREP_RECOMPILE_END;

#include "initSettings.inc.sqf"

// The icon set a group leader can pick from. These are the CfgMarkers suffixes -
// the side letter in front of them comes from FUNC(getGroupMarkerShape), so one
// list serves all three sides.
GVAR(availableMarkerIcons) = [
    "inf",
    "motor_inf",
    "mech_inf",
    "air",
    "armor",
    "recon",
    "antiair",
    "art",
    "hq",
    "installation",
    "maint",
    "med",
    "mortar",
    "naval",
    "ordnance",
    "plane",
    "service",
    "support",
    "uav",
    "unknown"
];

// Every marker colour the game knows, upper-cased once here so the preferred and
// blacklist settings can be compared against it without case games at runtime.
GVAR(availableMarkerColors) = [
    "true" configClasses (configFile >> "CfgMarkerColors"),
    {toUpper configName _x}
] call CBA_fnc_filter;

// Markers this machine drew last pass. Local, always - the whole system is one
// local draw off shared group variables, so nothing is ever broadcast.
GVAR(markers) = [];

GVAR(settingsAdded) = false;
GVAR(buddyAdded) = false;

// Whether the group-change watcher is up. One per client - see FUNC(init).
GVAR(groupWatch) = false;
GVAR(loopRunning) = false;

// An admin's own switch for the god view. On by default so a logged-in admin
// gets the full picture without asking; #tacbft bft.view drops them back to what
// their group actually sees, which is the only way to check crypto from inside.
GVAR(adminView) = true;

// ------------------------------------------------------------ tracks -----
// This player's track table, keyed by hashValue of the reporting object, and
// the list FUNC(drawTracks) draws from. Local: sampling sends nothing.
GVAR(tracks) = createHashMap;
GVAR(drawList) = [];
GVAR(iconCache) = createHashMap;
GVAR(trackPfh) = -1;
// The link: its state, when a working link went red (-1: no note), when a
// device was last equipped (-1: none).
GVAR(link) = LINK_RED;
GVAR(redSince) = -1;
GVAR(equippedAt) = -1;
GVAR(reportSerial) = 0;
// Synced by the server (FUNC(addReportedTrack), FUNC(assignTargetNumber)).
// A JIP client may already hold the broadcast value.
if (isNil QGVAR(reported)) then {GVAR(reported) = []};
if (isNil QGVAR(targetNumbers)) then {GVAR(targetNumbers) = []};

// -------------------------------------------------------- mode and menus -----
// SETTINGS > BFT's filters from the profile, and the icon menu's pins.
GVAR(filters) = +(profileNamespace getVariable [PROFILE_FILTERS, createHashMap]);
if !(GVAR(filters) isEqualType createHashMap) then {GVAR(filters) = createHashMap};
GVAR(path) = "";
GVAR(rangeLine) = "";
GVAR(locked) = "";

// ------------------------------------------------------------ layers -----
// What is on and off per device class (FUNC(setLayer)), from the profile, how
// each layer showed when FUNC(drawPrepare) last ran, and the layer of each
// marker class asked for (FUNC(markerLayer)).
GVAR(layers) = +(profileNamespace getVariable [PROFILE_LAYERS, createHashMap]);
if !(GVAR(layers) isEqualType createHashMap) then {GVAR(layers) = createHashMap};
// HEIGHT SHADING's cache (FUNC(drawHeight)): the view it was built for, the cell
// size, the ground read per cell, and the triangle list per colour band.
GVAR(heightKey) = [];
GVAR(heightStep) = 0;
GVAR(heightCells) = createHashMap;
GVAR(heightBands) = [];
GVAR(drawShow) = createHashMap;
GVAR(markerLayers) = createHashMap;
// Rows other addons supply for a layer (FUNC(registerLayer)): layer -> [code].
GVAR(layerProviders) = createHashMap;
// Channel layers (FUNC(registerChannelLayer)): id -> name or code, and the
// order they came in.
GVAR(channelLayers) = createHashMap;
GVAR(channelLayerOrder) = [];
// The shaped rows FUNC(drawPrepare) passed (FUNC(shapeDraw) draws them), and
// the CfgMarkers icon paths of measure points: class -> path.
GVAR(drawShapes) = [];
GVAR(measureIcons) = createHashMap;
// Runways and helipads (FUNC(scanTerrain)).
GVAR(runways) = [];
GVAR(helipads) = [];
GVAR(terrainScanned) = false;

// THE BFT TILE and SETTINGS > BFT are offered in XEH_postInit: tacpad_apps
// is not one of this addon's requiredAddons, so its preInit may not have run yet.

ADDON = true;
