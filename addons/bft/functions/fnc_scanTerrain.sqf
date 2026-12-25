#include "script_component.hpp"
/*
 * Author: YonV
 * Runways and helipads at start, then dynamic airports again every
 * TERRAIN_RESCAN_S seconds (DESIGN_VIEWS.md section 6). Client only.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_bft_fnc_scanTerrain
 *
 * Public: No
 */

if (!hasInterface || GVAR(terrainScanned)) exitWith {};
GVAR(terrainScanned) = true;

[] call FUNC(scanAirfields);
[] call FUNC(scanHelipads);
[{[] call FUNC(scanAirfields)}, TERRAIN_RESCAN_S] call CBA_fnc_addPerFrameHandler;
