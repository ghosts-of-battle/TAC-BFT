#include "script_component.hpp"

ADDON = false;

PREP_RECOMPILE_START;
#include "XEH_PREP.hpp"
PREP_RECOMPILE_END;

#include "initSettings.inc.sqf"

// ALL CLIENT STATE, in world positions. Nothing here belongs to a map control,
// so the same ruler stands on the vanilla map and on the tablet's screen.

// The tool taking map clicks, "" for none. One at a time.
GVAR(tool) = "";

// Where the cursor is on whichever map it last moved over, [] off the maps.
GVAR(cursor) = [];

// RULER: a first point waiting for its second, and the measured pair.
GVAR(anchor) = [];
GVAR(ruler) = [];
// The map a ruler press landed on, so its release can tell a drag from a click.
// A control, so it lives in uiNamespace - missionNamespace cannot serialize it.
uiNamespace setVariable [QGVAR(pressMap), controlNull];

// PROTRACTOR: [centre, arm bearing], the bearing -1 while the arm follows the
// cursor.
GVAR(protractor) = [];

// ROUTE: the waypoints, in order.
GVAR(route) = [];

// ROAD ROUTE: the points pressed, a leg between each two -
// [state, road points, metres] (FUNC(roadAdd)) - and the route's number, so an
// answer for a cleared route is dropped.
GVAR(road) = [];
GVAR(roadLegs) = [];
GVAR(roadGen) = 0;

// RINGS: the centre the rings are drawn about, [] for none.
GVAR(rings) = [];

// LOS: a first point waiting for its second, and the answer -
// [from, to, clear, where blocked] (FUNC(losCheck)).
GVAR(losFrom) = [];
GVAR(los) = [];
// The measured line's height profile - [heights, eye, target] (FUNC(profile)).
GVAR(losProfile) = [];

// VIEWSHED: [centre, radius, rings, sectors, eye ASL, next ray], the two
// triangle lists the cells have been sorted into so far, and the per-frame
// handler computing the rest (-1 for none).
GVAR(viewshed) = [];
GVAR(vsSeen) = [];
GVAR(vsHidden) = [];
GVAR(vsHandle) = -1;

// The frame an app last closed on (FUNC(hasInput)).
GVAR(closedFrame) = -1;

// Where this terrain's grid squares fall, worked out on the first grid asked
// for - see FUNC(gridCalibrate). [] until then.
GVAR(gridCal) = [];
// This terrain's geo point for READ GRID's second line, worked out on first
// use (FUNC(geoText)); [] until then, [false] for a terrain with none.
GVAR(geo) = [];

// The dot drawn at a measured point, read off config.
GVAR(dotIcon) = getText (configFile >> "CfgMarkers" >> DOT_MARKER >> "icon");

ADDON = true;
