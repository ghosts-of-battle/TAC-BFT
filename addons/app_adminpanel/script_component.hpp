#define COMPONENT app_adminpanel
#define COMPONENT_BEAUTIFIED Admin Panel
#include "\z\tacbft\addons\main\script_mod.hpp"

// #define DEBUG_MODE_FULL
// #define DISABLE_COMPILE_CACHE

#ifdef DEBUG_ENABLED_APP_ADMINPANEL
    #define DEBUG_MODE_FULL
#endif
#ifdef DEBUG_SETTINGS_APP_ADMINPANEL
    #define DEBUG_SETTINGS DEBUG_SETTINGS_APP_ADMINPANEL
#endif

#include "\z\tacbft\addons\main\script_macros.hpp"

#include "\z\tacbft\addons\tacpad\shared.inc.hpp"
#include "\z\tacbft\addons\tacpad_apps\shared.inc.hpp"

// THE ADMIN PANEL (user, 2026-12-20: layout E with D's top bar). Written new
// from the old console's feature list; the old one is GPL-3 and none of it is
// copied. The app id, its title and the server's machine id.
#define APP_ID "adminpanel"
#define APP_TITLE "TAC//ADMIN"
#define SERVER_ID 2
// Pause / Break, the old console's key, and ESC.
#define KEY_PAUSE 197
#define KEY_ESCAPE 1
// What the engine's admin command answers for the logged-in admin (#login).
#define ADMIN_LOGGED_IN 2
// The game's spectator screen, and how long to wait for it or for the host
// to open (s).
#define IDD_SPECTATOR 60492
#define SPECTATOR_WAIT 5
#define OPEN_WAIT 5

// THE LAYOUT, in shares of the map area: the left pane (what you can pick),
// the right pane (what you do), the code box's rows, a row's height over a list
// row, and the camera's ratio (width over height, in screen pixels).
#define LEFT_W 0.22
#define RIGHT_W 0.25
#define CODE_ROWS 8
// The code box's title (FUNC(code)).
#define CODE_TITLE "CODE (SQF) - WRITE IT IN THE BOX, PICK WHERE IT RUNS, PRESS RUN"
#define ROW_K 1.35
#define CAM_RATIO 1.7778
#define CAM_NAME "tacbft_adminpanel_cam"
#define CAM_TEXTURE "#(argb,1024,576,1)r2t(tacbft_adminpanel_cam,1.7778)"
// Behind and above him in 3RD PERSON (m), how far ahead the 1ST PERSON camera
// looks (m), and the field of view.
#define CAM_BACK -3.5
#define CAM_UP 1.8
#define CAM_LOOK 50
#define CAM_EYE_AHEAD 0.15
#define CAM_FOV 0.7

// THE TABS. Left: what the list and the map show. Right: what you do to the
// man you picked. The top bar: the server's pages, shown in the right pane.
#define TABS_LEFT [["players", "PLAYERS"], ["vehicles", "VEHICLES"], ["ai", "AI"], ["markers", "MARKERS"]]
#define TABS_RIGHT [["actions", "ACTIONS"], ["find", "FIND"], ["medical", "MEDICAL"], ["vehicle", "VEHICLE"], ["skills", "SKILLS"]]
// THE SKILLS TAB (FUNC(tabSkills)): the places in [medic, engineer, EOD, UAV]
// (FUNC(skillsOf)), and how long after a press it is drawn again.
#define SKILL_MEDIC 0
#define SKILL_ENGINEER 1
#define SKILL_EOD 2
#define SKILL_UAV 3
#define SKILLS_REDRAW_S 0.5
// TABS FROM OTHER MODS (user, 2026-12-20: "move skills to unit"): a mod adds
// a tab by a class here - label, and function, called with [body, width, row
// height, the man] like the panel's own tabs. TAC//UNIT adds QUALS.
#define CFG_ADMIN_TABS "CfgTacbftAdminTabs"
#define TABS_PER_ROW 3
#define TOP_PAGES [["world", "TIME / WEATHER"], ["mission", "MISSION"], ["messages", "MESSAGES"], ["server", "SERVER"]]
#define TOP_PAGE_W [0.11, 0.07, 0.08, 0.06]
#define TOP_CLOSE_W 0.06

// THE CODE BOX's targets, and how many runs and return lines it keeps.
#define CODE_TARGETS [["server", "SERVER"], ["local", "LOCAL"], ["remote", "REMOTE"]]
#define CODE_HISTORY_MAX 50
#define CODE_LOG_MAX 30
#define CODE_LOG_SHOWN 2
#define CODE_RESULT_MAX 400
// How long the server waits for an action's answer, s, and its longest text
// (FUNC(srvAnswer)).
#define ANSWER_WAIT 30
#define ANSWER_MAX 200

// ENGINE RANKS, low to high, with their short names.
#define RANKS [["PRIVATE", "PTE"], ["CORPORAL", "CPL"], ["SERGEANT", "SGT"], ["LIEUTENANT", "LT"], ["CAPTAIN", "CPT"], ["MAJOR", "MAJ"], ["COLONEL", "COL"]]

// TIME presets ("dawn" and "dusk" come from the map's own sunrise and sunset),
// and WEATHER presets [overcast, rain, fog].
#define TIME_PRESETS [["dawn", "DAWN"], ["noon", "NOON"], ["dusk", "DUSK"], ["midnight", "MIDNIGHT"]]
#define TIME_NOON 12
#define TIME_DUSK_EARLY 0.5
#define TIME_DAWN_ELSE 6
#define TIME_DUSK_ELSE 18
#define WEATHER_PRESETS [["clear", "CLEAR", [0, 0, 0]], ["cloudy", "CLOUDY", [0.6, 0, 0.05]], ["storm", "STORM", [1, 1, 0.1]], ["fog", "FOG", [0.4, 0, 0.6]]]

// MARK HIM, 1 M SOUTH (user, 2026-12-20): the kinds, and for each colour the
// classes tried in order - the first this modset has is the one made.
#define MARK_SOUTH 1
#define MARK_KINDS [["smoke", "SMOKE"], ["flare", "HAND FLARE"], ["strobe", "IR STROBE"]]
#define MARK_SMOKE [["white", "WHITE", ["SmokeShell"]], ["green", "GREEN", ["SmokeShellGreen"]], ["red", "RED", ["SmokeShellRed"]], ["yellow", "YELLOW", ["SmokeShellYellow"]], ["purple", "PURPLE", ["SmokeShellPurple"]], ["blue", "BLUE", ["SmokeShellBlue"]], ["orange", "ORANGE", ["SmokeShellOrange"]]]
#define MARK_FLARE [["white", "WHITE", ["ACE_HandFlare_White", "F_20mm_White"]], ["red", "RED", ["ACE_HandFlare_Red", "F_20mm_Red"]], ["green", "GREEN", ["ACE_HandFlare_Green", "F_20mm_Green"]], ["yellow", "YELLOW", ["ACE_HandFlare_Yellow", "F_20mm_Yellow"]]]
#define MARK_STROBE [["ir", "IR", ["ACE_IR_Strobe_Effect", "B_IRStrobe"]]]

// UNSTUCK 2 M (user, 2026-12-20): the step, and the four ways [word, east, north].
#define NUDGE_M 2
#define NUDGE_WAYS [["N", 0, 1], ["S", 0, -1], ["E", 1, 0], ["W", -1, 0]]

// SEND HIM THERE / UNSTUCK: how far from the spot a free place may be (m).
#define SAFE_RADIUS 10
// FUNC(safePos): where a downward probe for a deck starts (m ASL), the sea's
// surface (m ASL), and how high above the ground a spot is not "on the ground" (m).
#define SURFACE_PROBE_ASL 500
#define SEA_LEVEL 0
#define GROUND_ABOVE_M 1
// GO TO / BRING into an aircraft (FUNC(cltLocal) "seat"): how long he may take
// to get out of what he is in, s.
#define SEAT_WAIT 5
// UNSTUCK (FUNC(srvAct), FUNC(cltLocal) "upright"): straight up, for a vehicle off the ground.
#define VECTOR_UP [0, 0, 1]

// PICKING ON THE MAP: how near the press a thing must be, in screen units.
#define PICK_NEAR 0.04

// THE MAP'S MARKS: the dot, its size and the picked one's (as the BFT's pane
// marks), and the label's size and font.
#define MAP_DOT "\a3\ui_f\data\map\markers\military\dot_ca.paa"
#define MAP_DOT_PX 12
#define MAP_DOT_ON_PX 22
#define MAP_TEXT 0.045
#define MAP_FONT "RobotoCondensedBold"

// THE SERVER'S READINGS, every few seconds while an admin is on: the period
// (s), and the FPS colours' floors.
#define STATS_PERIOD 5
#define FPS_GOOD 40
#define FPS_FAIR 30
#define FPS_POOR 20

// THE REFRESH: how often the panel redraws itself (s), and how often the picked
// man's FPS is asked for.
#define REFRESH_PERIOD 2
#define FPS_ASK_PERIOD 10

// A PRESS THAT NEEDS A SECOND PRESS (BAN, KICK, END MISSION, HIS GROUP): how
// long the first one holds (s).
#define ARM_SECS 5

// MESSAGES: how many are kept, and the answer's colours.
#define MSG_KEPT 50
#define MSG_MAX_CHARS 300
#define MSG_TO_ALL "all"
#define MSG_TO_ADMINS "admins"

// THE SHOT LOG: how often a client sends what it fired to the server (s).
#define SHOTS_PERIOD 10

// ACE: the medical addon, and the ACE body parts a STABILIZE bandages, and the
// most passes it makes.
#define ACE_MEDICAL (isClass (configFile >> "CfgPatches" >> "ace_medical"))
#define ACE_ARSENAL (isClass (configFile >> "CfgPatches" >> "ace_arsenal"))
#define ACE_PARTS ["head", "body", "leftarm", "rightarm", "leftleg", "rightleg"]
#define ACE_BANDAGE "FieldDressing"
#define STABILIZE_PASSES 12

// Colours: the server FPS readout, and the panel's notifications.
#define RGBA_GOOD TILE_GREEN
#define RGBA_FAIR TILE_AMBER
#define RGBA_POOR [0.9, 0.5, 0.15, 1]
#define RGBA_BAD [0.85, 0.2, 0.1, 1]
#define NOTE_TITLE "TAC//ADMIN"
// EXPORT MARKERS (FUNC(markers), user 2026-12-24): the profile variable, one
// set per map; a polyline needs two points (four numbers); the notices and the
// clipboard's first line.
#define MARKS_PROFILE "tacbft_app_adminpanel_markers_%1"
#define MARKS_LINE_MIN 4
#define MARKS_SAVED "%1 markers saved for %2."
#define MARKS_LOADED "%1 of %2 markers put back."
#define MARKS_COPIED "%1 markers copied."
#define MARKS_HEADER "// TAC-BMS markers, %1, %2 markers. Paste into a mission or a debug console."

// The overlay screen (config.cpp): the message box, and its size.
#define OVERLAY_MESSAGES "messages"
#define OVERLAY_MSG_W 0.42
#define OVERLAY_MSG_H 0.5
