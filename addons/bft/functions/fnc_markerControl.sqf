#include "script_component.hpp"
/*
 * Author: YonV
 * The control a marker carries by itself (user, 2026-12-13: "lz marker includes
 * an lz control point; same with any marker named after its control point"):
 * the CfgTacbftMeasures type that names the class as its pointIcon or in its
 * markers[], for a type that can go on a marker (MARKER in draw[]).
 *
 * Arguments:
 * 0: CfgMarkers class <STRING>
 *
 * Return Value:
 * Measure type id, "" for none <STRING>
 *
 * Example:
 * ["iconcasilz"] call tacbft_bft_fnc_markerControl
 *
 * Public: Yes
 */

params [["_class", "", [""]]];

if (isNil QGVAR(markerControls)) then {
    private _map = createHashMap;
    {
        if !(MEASURE_DRAW_MARKER in (_y get "draw")) then {continue};
        private _id = _x;
        {_map set [toLowerANSI _x, _id]} forEach (([_y get "pointicon"] + (_y get "markers")) - [""]);
    } forEach ([] call FUNC(measureTypes));
    GVAR(markerControls) = _map;
};
GVAR(markerControls) getOrDefault [toLowerANSI _class, ""]
