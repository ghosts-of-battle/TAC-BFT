#include "script_component.hpp"
/*
 * Author: YonV
 * The RGBA of a colour picked in the bar: an APP-6 standard identity colour
 * (its medium shade, STD_COLOURS), a CfgMarkerColors class, or Default - the
 * marker icon's own colour.
 *
 * Arguments:
 * 0: Colour key <STRING>
 * 1: Marker class, for Default <STRING> (optional, default "")
 *
 * Return Value:
 * RGBA <ARRAY>
 *
 * Example:
 * ["blufor"] call tacbft_draw_fnc_colourOf
 *
 * Public: No
 */

params [["_key", COLOUR_DEFAULT, [""]], ["_icon", "", [""]]];

private _std = (STD_COLOURS) findIf {(_x # 0) isEqualTo _key};
if (_std > -1 && GVAR(app6)) exitWith {+(((STD_COLOURS) # _std) # 3)};
if (_std > -1) then {_key = (STD_GAME) get _key};
if (_key isEqualTo "Default") exitWith {
    private _own = configFile >> "CfgMarkers" >> _icon >> "color";
    [[1, 1, 1, 1], _own call BIS_fnc_colorConfigToRGBA] select (count getArray _own isEqualTo 4)
};
private _cfg = configFile >> "CfgMarkerColors" >> _key >> "color";
[[1, 1, 1, 1], _cfg call BIS_fnc_colorConfigToRGBA] select (count getArray _cfg isEqualTo 4)
