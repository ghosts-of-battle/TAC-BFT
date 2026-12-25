#include "script_component.hpp"

ADDON = false;

PREP_RECOMPILE_START;
#include "XEH_PREP.hpp"
PREP_RECOMPILE_END;

#include "initSettings.inc.sqf"

// THE SERVER'S STATE (TAC-BFT docs/DESIGN_C2_APP.md): the measures and plain
// drawings (id -> measure) and their serial; the board per side; the last
// board each side was sent; per squad the reporter's last position and what
// he is inside.
if (isServer) then {
    GVAR(measures) = createHashMap;
    GVAR(serial) = 0;
    GVAR(boards) = createHashMap;
    GVAR(boardSent) = createHashMap;
    GVAR(squadState) = createHashMap;
    // The state kept in the database (FUNC(srvStateLoad), FUNC(srvStateSave)):
    // whether it is in, and the text last written.
    GVAR(stateLoaded) = true;
    GVAR(stateSent) = "";
};

// THE PUBLISHED LIST: measures as [key, value] pairs, oldest first. A JIP
// client may already hold the server's (not checked when), so it is only
// started empty when nothing is there.
if (isNil QGVAR(measureList)) then {GVAR(measureList) = []};
// This machine's hashmap copies of the published list and boards.
GVAR(measureSeen) = 0;
GVAR(measureCache) = [];
GVAR(boardCache) = createHashMap;
// MAP FIRST: the measure picked in the LIST tab, by id (FUNC(paneLayer)).
GVAR(listPick) = "";

// The player's last position and which warning areas he is inside; the
// prompted report (prompt mode); the app's new measure.
GVAR(lastPos) = [];
GVAR(inside) = createHashMap;
GVAR(event) = [];
GVAR(newType) = "phase_line";
GVAR(newName) = "";
// The board: the open menu ([kind, clicked rectangle, args...], [] for none),
// the squad whose override is being typed ("" for none), the override text,
// and what the last redraw saw (the published board, the time).
GVAR(menu) = [];
GVAR(overrideFor) = "";
GVAR(overrideText) = "";
GVAR(boardSeen) = [[], -1];
// The C2 DRAW cell being drawn on the map, "" for none (FUNC(drawAction)).
GVAR(drawing) = "";

// THE C2 TILE is put up in postInit, behind the setting GVAR(on): a server's
// CBA value may not be on a client yet in preInit (not checked).

ADDON = true;
