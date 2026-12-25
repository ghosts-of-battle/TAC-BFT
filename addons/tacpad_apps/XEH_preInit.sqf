#include "script_component.hpp"

ADDON = false;

PREP_RECOMPILE_START;
#include "XEH_PREP.hpp"
PREP_RECOMPILE_END;

#include "initSettings.inc.sqf"

// Which thread the docked reader is showing, "" for the list. Client state,
// not the engine's - the reader is a view onto the index, not a second store.
GVAR(readerThread) = "";
GVAR(readerLog) = false;

// Which net tab the reader is on. "ALL" is every mailbox the player can see.
GVAR(readerNet) = "ALL";

// Which section of the settings app is open. It survives the app being closed
// and reopened, because reopening it is how it changes section.
GVAR(settingsSection) = "setup";
// Where the settings pane was scrolled to, kept across the rebuild a change
// causes (FUNC(appSettings)).
GVAR(settingsScroll) = 0;
// One section alone, no rail: the ATAK's SETTINGS > COLOUR (tacbft_atak,
// user 2026-12-24: "a color scheme set up in there, like there is on the
// battle management system"). Kept across a setting's reopen; the ATAK clears it.
GVAR(settingsAlone) = false;

// SECTIONS ANOTHER ADDON ADDS TO THE SETTINGS APP, in rail order after this
// addon's own: [key, rail label, code answering the rows]. The rows are the
// ones FUNC(appSettings) draws - [label, value, action, down action, locked,
// glyphs]. tacbft_devices adds DEVICES and DEVICE KEYS in its own preInit.
GVAR(settingsSections) = [];

// The man picked out in the squad rail and the squad table (tacbft_app_squad).
// Selection is what the MESSAGE button addresses and what the accent edge
// marks.
GVAR(squadSelected) = objNull;
// MAP FIRST's LOG pane: the picked notice, [grid position, title] (FUNC(appLogPane)).
GVAR(logPick) = [];

// TILES OTHER ADDONS ADD to the band (FUNC(tileData)): id -> code answering
// a list of tile entries, [] when it has none to show. tacbft_devices' VEHICLE
// tile, which exists only on the vehicle tablet, comes in this way, and the
// tacbft_app_* addons' tiles (DESIGN_OS.md 7.4 step 11).
GVAR(tileProviders) = createHashMap;

// Registered in preInit so the shell knows the whole suite before a map can be
// opened. Whether any of them is actually drawn is the player's setting, read
// by the shell at build time - registering is not the same as showing.
//
// Order here is the order they claim their idc blocks, and the order the shell
// builds them in.
["tiles", "LIVE TILES", DEFAULT_TILES, FUNC(panelTiles), FUNC(panelTiles), 2] call EFUNC(tacpad,register);
["squad", "SQUAD", DEFAULT_SQUAD, FUNC(panelSquad), FUNC(panelSquad), 2] call EFUNC(tacpad,register);
["reader", "TAC//MSG - READER", DEFAULT_READER, FUNC(panelReader), FUNC(panelReader), 3] call EFUNC(tacpad,register);
// MAP TOOLS ANSWERS TO ITS OWN SWITCH. Three rows of four buttons is a lot of
// map to give up, so the TOOLS button in the strip under the reader turns the
// bar off without touching the rest of the suite - see FUNC(panelToolsBtn).
// Shown by default, so a mission that never presses it is unchanged.
// The tools are tacbft_maptools' and this is their front end. Not a required
// addon: a build without it has no strip, rather than a strip of dead buttons.
["tools", "MAP TOOLS", DEFAULT_TOOLS, FUNC(panelTools), {}, 2, true, {
    (missionNamespace getVariable [QEGVAR(maptools,on), false]) && {!isNil QEFUNC(maptools,start)} && {missionNamespace getVariable [QGVAR(toolsShown), true]}
}] call EFUNC(tacpad,register);
// THE TWO STRIPS ARE BUTTONS, NOT PANELS - registered chromeless, so no title
// bar, no rule and no title. A header reading SETTINGS over a cell reading
// SETTINGS is the same word twice, and on a control this short the bar was half
// its height. The empty title is what a chromeless panel gets asked for.
//
// tacbft_adminpanel registers a third between them when it is loaded.
["toolsbtn", "", DEFAULT_TOOLSBTN, FUNC(panelToolsBtn), {}, 2, false] call EFUNC(tacpad,register);
["settings", "", DEFAULT_SETTINGS, FUNC(panelSettings), {}, 2, false] call EFUNC(tacpad,register);
["hide", "", DEFAULT_HIDE, FUNC(panelHide), {}, 2, false] call EFUNC(tacpad,register);

// Under the strips, chromeless like them, and refreshed on a two-second tick so
// the hold after a press counts itself down rather than sitting there looking
// broken.
["tic", "", DEFAULT_TIC, FUNC(panelTic), FUNC(panelTic), 2, false] call EFUNC(tacpad,register);

// SHOW ALL is the only thing the master hide switch leaves behind, so it is the
// only pinned panel. The settings strip used to be pinned for it, which meant
// hiding the suite left a gear on the map with nothing to configure.
EGVAR(tacpad,pinned) pushBackUnique "hide";

ADDON = true;
