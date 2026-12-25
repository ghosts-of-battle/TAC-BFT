#include "script_component.hpp"
/*
 * Author: YonV
 * "MY GRID" and this player's grid, for MSG's MY GRID quick reply and the
 * compose MY GRID button (user, 2026-12-24: "a button to add my grid", "the
 * first quick reply should be my grid"). The ten-digit grid when the map tools
 * are loaded (tacbft_maptools_fnc_gridText), else the game's own.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * The text <STRING>
 *
 * Example:
 * [] call tacbft_tacpad_fnc_myGrid
 *
 * Public: No
 */

private _unit = call CBA_fnc_currentUnit;
private _grid = if (isNil QEFUNC(maptools,gridText)) then {mapGridPosition _unit} else {[getPosASL _unit] call EFUNC(maptools,gridText)};
format [MY_GRID_TEXT, _grid]
