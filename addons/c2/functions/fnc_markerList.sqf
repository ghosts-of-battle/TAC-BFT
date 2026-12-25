#include "script_component.hpp"
/*
 * Author: YonV
 * Every marker this player sees that a board column can track (JMSB
 * docs/DESIGN_C2_APP.md, Clicking a column title, "Map markers"): the markers
 * placed from the BFT bar on a shared channel (not MY MAP, which the server
 * never holds), then the game's map markers that show (alpha above 0).
 *
 * Arguments:
 * None
 *
 * Return Value:
 * [[column key "mk:<name>", label], ...] <ARRAY>
 *
 * Example:
 * [] call tacbft_c2_fnc_markerList
 *
 * Public: No
 */

private _list = [];
if (!isNil QEFUNC(draw,items)) then {
    {
        // A marker that is a measure the board can track is in the measures already.
        private _tracked = ([_x] call OPTFUNC(draw,measureOf)) isNotEqualTo ""
            && {(([_x getOrDefault ["tag", ""]] call EFUNC(bft,measureType)) getOrDefault ["board", 0]) isEqualTo 1};
        if (!_tracked && {(_x getOrDefault ["kind", ""]) isEqualTo DRAW_KIND_MARKER} && {(_x getOrDefault ["channel", ""]) isNotEqualTo DRAW_CHANNEL_MINE}) then {
            private _id = _x get "id";
            _list pushBack [MARKER_KEY + _id, ([_id] call FUNC(markerGet)) param [0, ""]];
        };
    } forEach ([] call OPTFUNC(draw,items));
};
{
    if (markerAlpha _x > 0) then {
        _list pushBack [MARKER_KEY + _x, ([_x] call FUNC(markerGet)) param [0, ""]];
    };
} forEach allMapMarkers;
_list select {(_x # 1) isNotEqualTo ""}
