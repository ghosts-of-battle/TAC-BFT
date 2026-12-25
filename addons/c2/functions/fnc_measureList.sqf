#include "script_component.hpp"
/*
 * Author: YonV
 * The side's measures and plain drawings as hashmaps, oldest first, on any
 * machine: built from the published GVAR(measureList) ([key, value] pairs per
 * measure, FUNC(publish)) and kept until the list changes. The answer is
 * shared - read it, do not change it.
 *
 *     measure  id, type ("" for a plain drawing), name, owner, shape, points,
 *              size, alt, board, side, by, source, created;
 *              a plain drawing also colour, dash, audience
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Measures <ARRAY of HASHMAPs>
 *
 * Example:
 * private _all = [] call tacbft_c2_fnc_measureList
 *
 * Public: Yes
 */

private _raw = missionNamespace getVariable [QGVAR(measureList), []];
if (_raw isNotEqualTo GVAR(measureSeen)) then {
    GVAR(measureSeen) = _raw;
    GVAR(measureCache) = _raw apply {createHashMapFromArray _x};
};
GVAR(measureCache)
