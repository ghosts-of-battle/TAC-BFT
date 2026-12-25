#include "script_component.hpp"
/*
 * Author: YonV
 * One type of the measure type table (FUNC(measureTypes)).
 *
 * Arguments:
 * 0: Type id <STRING>
 *
 * Return Value:
 * Its properties, an empty map for an unknown id <HASHMAP>
 *
 * Example:
 * ["loa"] call tacbft_bft_fnc_measureType
 *
 * Public: Yes
 */

params [["_id", "", [""]]];

([] call FUNC(measureTypes)) getOrDefault [_id, createHashMap]
