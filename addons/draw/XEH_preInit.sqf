#include "script_component.hpp"

ADDON = false;

PREP_RECOMPILE_START;
#include "XEH_PREP.hpp"
PREP_RECOMPILE_END;

#include "initSettings.inc.sqf"

// THE SERVER'S STORE (DESIGN_BFT_UI.md section 14, "Stored per mission"):
// id -> item, the serial ids come from, whether it changed since the last
// write, and whether this mission's items have been loaded (nothing is
// written before).
if (isServer) then {
    GVAR(store) = createHashMap;
    GVAR(serial) = 0;
    GVAR(dirty) = false;
    GVAR(loaded) = false;
    // UNDO: each player's changes to the shared drawings, by Steam ID -
    // [undo list, redo list] of [id, before, after] (FUNC(srvHistory)).
    GVAR(history) = createHashMap;
};

// UNDO on this machine: this player's changes in order - UNDO_SERVER, or
// [UNDO_MINE, id, before, after] for MY MAP - what can be redone, and whether
// a shared one is waiting for the server (FUNC(undo)).
GVAR(undo) = [];
GVAR(redo) = [];
GVAR(undoWait) = false;

// This machine: MY MAP's items, the copy of the published list, the worked
// out axis and graphic shapes.
GVAR(mine) = createHashMap;
// Until when a second press on DELETE EVERY MARK AND DRAWING deletes
// (FUNC(clearAll)).
GVAR(clearArmed) = -1;
GVAR(mineSerial) = 0;
GVAR(itemCache) = [];
GVAR(geomCache) = createHashMap;
// NAV's route, the points still ahead (FUNC(navStore)); the one he goes to now;
// what the mouse holds of it, [point, is it the line, the press]; its tick.
GVAR(navRoute) = [];
GVAR(navTo) = [];
// The squad's POINT HERE pointers on this machine: [pos, name, until] (FUNC(pointShow)).
GVAR(points) = [];
GVAR(navGrab) = [];
GVAR(navPFH) = -1;
// Where else the route can go, a button each on NAV's pane (FUNC(navPanel)):
// [label, code answering whether it shows now, code for the press].
GVAR(navSends) = [];

ADDON = true;
