#include "script_component.hpp"
/*
 * Author: YonV
 * The C2 measures in the world, through the AiTR goggles (design c2_app.hud),
 * those this player's squad owns (FUNC(owns)): a line drawn on the ground
 * within LINE_RANGE, an area's outline (tacbft_bft_fnc_shapeOutline) the
 * same, its label and distance at its nearest point; a point as a plain dot
 * beyond POINT_DOT_RANGE, its icon, label and distance within. Each in its
 * type's colour (CfgTacbftMeasures). With the player's HUD off only the
 * hudlocked types draw (LOA, no fire area). Plain drawings stay on the map.
 * Draw3D, this machine only.
 *
 * Arguments:
 * None
 *
 * Return Value:
 * None
 *
 * Example:
 * [] call tacbft_c2_fnc_draw
 *
 * Public: No
 */

private _list = [] call FUNC(measureList);
if (_list isEqualTo [] || {isNil QEFUNC(ecoti,isActive)} || {!([] call (missionNamespace getVariable [QEFUNC(ecoti,isActive), {false}]))}) exitWith {};

private _me = getPosATL player;
private _side = side group player;
private _squad = groupId group player;
{
    private _type = _x get "type";
    if (_type isEqualTo "" || {(_x get "side") isNotEqualTo _side} || {!([_x, _squad] call FUNC(owns))}) then {continue};
    private _props = [_type] call EFUNC(bft,measureType);
    if (!GVAR(hud) && {(_props getOrDefault ["hudlocked", 0]) isNotEqualTo 1}) then {continue};
    private _colour = _props getOrDefault ["colour", COLOUR_INK];
    private _label = [_x] call FUNC(measureLabel);
    private _shape = _x get "shape";
    private _points = (_x get "points") apply {[_x # 0, _x # 1, 0]};
    if (_shape isEqualTo SHAPE_POINT) then {
        private _at = (_points # 0) vectorAdd [0, 0, HUD_UP];
        private _dist = _me distance2D (_points # 0);
        if (_dist > POINT_DOT_RANGE) then {
            drawIcon3D [DOT_ICON, _colour, _at, DOT_SIZE, DOT_SIZE, 0, "", 0];
        } else {
            drawIcon3D [POINT_ICON, _colour, _at, 1, 1, 0, format ["%1  %2 M", _label, round _dist], 2, HUD_SIZE, HUD_FONT, "center"];
        };
        continue;
    };
    private _closed = !(_shape in [SHAPE_LINE, SHAPE_ARROW]);
    private _path = if (_closed) then {
        ([_shape, _x get "points", _x get "size"] call EFUNC(bft,shapeOutline)) apply {[_x # 0, _x # 1, 0]}
    } else {_points};
    if (count _path < 2) then {continue};
    ([_me, _path, _closed] call FUNC(nearest)) params ["_near", "_dist"];
    if (_dist > LINE_RANGE) then {continue};
    if (_closed) then {_path pushBack (_path # 0)};
    for "_i" from 0 to (count _path - 2) do {
        drawLine3D [(_path # _i) vectorAdd [0, 0, LINE_LIFT], (_path # (_i + 1)) vectorAdd [0, 0, LINE_LIFT], _colour];
    };
    drawIcon3D ["", _colour, _near vectorAdd [0, 0, HUD_UP], 0, 0, 0, format ["%1  %2 M", _label, round _dist], 2, HUD_SIZE, HUD_FONT, "center"];
} forEach _list;
