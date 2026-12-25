#include "script_component.hpp"
/*
 * Author: YonV
 * Puts a map back on the player. Momentary, not a tool: it moves the map and
 * leaves whatever tool is running exactly as it was.
 *
 * The vehicle when there is one - on a fast mover the man and the aircraft are
 * not in the same grid square by the time the map finishes moving. The zoom is
 * left where the player put it: this is CENTRE, not RESET VIEW.
 *
 * Arguments:
 * 0: Map control <CONTROL>
 *
 * Return Value:
 * None
 *
 * Example:
 * [(findDisplay 12) displayCtrl 51] call tacbft_maptools_fnc_centre
 *
 * Public: Yes
 */

params [["_map", controlNull, [controlNull]]];

if (isNull _map) exitWith {};

private _at = player;
if !(isNull objectParent player) then {_at = objectParent player};

ctrlMapAnimClear _map;
_map ctrlMapAnimAdd [CENTRE_ANIM, ctrlMapScale _map, getPosATL _at];
ctrlMapAnimCommit _map;
