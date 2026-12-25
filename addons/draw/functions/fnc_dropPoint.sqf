#include "script_component.hpp"
/*
 * Author: YonV
 * Puts one mark on the map without the draw bar, saved like any the bar places:
 * shared with its channel, or kept in MY MAP.
 *
 * Arguments:
 * 0: Point [x, y] <ARRAY>
 * 1: Marker class <STRING>
 * 2: Colour key, "Default" for the mark's own <STRING>
 * 3: Channel id (FUNC(channels)) <STRING>
 * 4: Its text <STRING> (optional, default "")
 *
 * Return Value:
 * Dropped <BOOL>
 *
 * Example:
 * [getPosASL player, "iconcasilz", "Default", "SIDE", "LZ HAWK"] call tacbft_draw_fnc_dropPoint
 *
 * Public: Yes
 */

params [["_pos", [], [[]]], ["_icon", "", [""]], ["_colourKey", "", [""]], ["_channel", "", [""]], ["_text", "", [""]]];

if (count _pos < 2 || _channel isEqualTo "") exitWith {false};
if !(isClass (configFile >> "CfgMarkers" >> _icon)) then {_icon = ICON_FALLBACK};

private _item = createHashMapFromArray [
    ["kind", KIND_MARKER],
    ["channel", _channel],
    ["points", [[_pos # 0, _pos # 1]]],
    ["colour", [_colourKey, _icon] call FUNC(colourOf)],
    ["colourKey", _colourKey],
    ["width", SIZE_DEFAULT],
    ["size", SIZE_DEFAULT],
    ["dir", 0],
    ["text", _text select [0, TEXT_MAX]],
    ["icon", _icon],
    ["info", [[_colourKey, false, false], [_icon, "", ""], [0, false, false], "", "", "", 0, ["", TIME_ZONE, false], -1]]
];
if (_channel isEqualTo CHANNEL_MINE) then {
    [_item toArray false] call FUNC(mineSave);
} else {
    [player, _item toArray false] remoteExecCall [QFUNC(srvItemSave), SERVER_OWNER];
};
true
