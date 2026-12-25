#include "script_component.hpp"
/*
 * Author: YonV
 * Wipes everything the tools drew: ruler, protractor, route, road route, rings, LOS,
 * viewshed (and the computation still filling it). Marks are not touched.
 * The running tool keeps running, onto a clean map.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_maptools_fnc_clear
 *
 * Public: Yes
 */

[] call FUNC(viewshedCancel);

GVAR(anchor) = [];
GVAR(ruler) = [];
GVAR(protractor) = [];
GVAR(route) = [];
GVAR(road) = [];
GVAR(roadLegs) = [];
GVAR(roadGen) = GVAR(roadGen) + 1;
GVAR(rings) = [];
GVAR(losFrom) = [];
GVAR(los) = [];
GVAR(losProfile) = [];
GVAR(viewshed) = [];
GVAR(vsSeen) = [];
GVAR(vsHidden) = [];
