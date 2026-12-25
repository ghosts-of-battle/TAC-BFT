#include "script_component.hpp"
/*
 * Author: YonV
 * Whether a key can go on the board, as a column or as one squad's own pick
 * in a column (FUNC(srvBoardColumn), FUNC(srvBoardTrack)): "" (clear), a map
 * marker ("mk:<name>") that is there, or a measure of the side whose type can
 * be a column. Server only.
 *
 * Arguments:
 * 0: Side <SIDE>
 * 1: Key <STRING>
 *
 * Return Value:
 * Valid <BOOL>
 *
 * Example:
 * [west, "mk:obj1"] call tacbft_c2_fnc_boardKeyValid
 *
 * Public: No
 */

params [["_side", sideUnknown, [sideUnknown]], ["_key", "", [""]]];

switch (true) do {
    case (_key isEqualTo ""): {true};
    case ((_key find MARKER_KEY) isEqualTo 0): {([_key select [count MARKER_KEY]] call FUNC(markerGet)) isNotEqualTo []};
    default {
        private _measure = GVAR(measures) getOrDefault [_key, createHashMap];
        _measure isNotEqualTo createHashMap && {(_measure get "side") isEqualTo _side}
            && {(([_measure get "type"] call EFUNC(bft,measureType)) getOrDefault ["board", 0]) isEqualTo 1}
    };
}
