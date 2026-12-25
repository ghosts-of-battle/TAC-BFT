#include "script_component.hpp"
/*
 * Author: YonV
 * The squads this mission declares, as addressable net names.
 *
 * A PAC addon's ORBAT (tacbft_groups_fnc_orbat) when one is loaded, else the
 * mission's own Dynamic_Groups >> group_setup rows, if its description.ext has
 * them; only the first field, the squad name, is read. Each name is the group
 * id of a live G: box the moment that squad has players in it. With neither,
 * the answer is empty and every caller falls back to plain group ids.
 *
 * Cached on first read: mission config cannot change at runtime.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Squad names <ARRAY> of <STRING>
 *
 * Example:
 * private _squads = [] call tacbft_messaging_fnc_squadNets
 *
 * Public: Yes
 */

if (!isNil QGVAR(squadNetsCache)) exitWith {+GVAR(squadNetsCache)};

// The ORBAT from one place - a PAC addon's when one is loaded.
private _rows = if (!isNil "tacbft_groups_fnc_orbat") then {([] call OPTFUNC(groups,orbat)) # 0} else {getArray (missionConfigFile >> "Dynamic_Groups" >> "group_setup")};
private _names = (_rows apply {_x param [0, ""]}) select {_x isEqualType "" && _x isNotEqualTo ""};

GVAR(squadNetsCache) = _names;
+_names
