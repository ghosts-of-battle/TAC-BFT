#include "script_component.hpp"
/*
 * Author: YonV
 * The measure type table (DESIGN_C2_APP.md "Measure type table"): every class
 * of CfgTacbftMeasures, read once and cached. Keys are all lower case:
 * id, displayname, short, meaning, shapes, colour, dash, fillalpha, layer, trigger,
 * range, reportable, alt, hudlocked, board, pointicon, markers, draw. The cached
 * map is returned as is - copy it before changing anything in it.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * Type id -> properties <HASHMAP>
 *
 * Example:
 * ([] call tacbft_bft_fnc_measureTypes) get "phase_line"
 *
 * Public: Yes
 */

if (!isNil QGVAR(measureTypes)) exitWith {GVAR(measureTypes)};

private _types = createHashMap;
{
    private _id = configName _x;
    _types set [_id, createHashMapFromArray [
        ["id", _id],
        ["displayname", getText (_x >> "displayName")],
        ["short", getText (_x >> "short")],
        ["meaning", getText (_x >> "meaning")],
        ["shapes", getArray (_x >> "shapes")],
        ["colour", getArray (_x >> "colour")],
        ["dash", getNumber (_x >> "dash")],
        ["fillalpha", getNumber (_x >> "fillAlpha")],
        ["layer", getText (_x >> "layer")],
        ["trigger", getText (_x >> "trigger")],
        ["range", getNumber (_x >> "range")],
        ["reportable", getNumber (_x >> "reportable")],
        ["alt", getNumber (_x >> "alt")],
        ["hudlocked", getNumber (_x >> "hudLocked")],
        ["board", getNumber (_x >> "board")],
        ["pointicon", getText (_x >> "pointIcon")],
        ["markers", getArray (_x >> "markers")],
        ["draw", getArray (_x >> "draw")]
    ]];
} forEach ("true" configClasses (configFile >> CFG_MEASURES));

GVAR(measureTypes) = _types;
_types
