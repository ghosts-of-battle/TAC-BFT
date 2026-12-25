#include "script_component.hpp"
/*
 * Author: YonV
 * FIND (user, 2026-12-20: "put the cam on a find tab"): the camera on him at
 * its real ratio, 1ST / 3RD PERSON and NVG, where he is, and MARK HIM 1 m
 * south of him - smoke, a hand flare or an IR strobe.
 *
 * THE PICTURE IS 16:9 IN PIXELS. The render target is made at 16:9
 * (CAM_TEXTURE) and the picture's height comes from its width in screen
 * pixels, so neither the screen's own ratio nor the pane's shape stretches it
 * (user: "make sure the ratio is right it looked weird in the past").
 *
 * Arguments:
 * 0: The tab's body <CONTROL>
 * 1: Width <NUMBER>
 * 2: Row height <NUMBER>
 * 3: What was picked <OBJECT>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_body, _w, _rowH, _target] call tacbft_app_adminpanel_fnc_tabFind
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_w", 0, [0]], ["_rowH", 0, [0]], ["_target", objNull, [objNull]]];

private _gy = PAD * HOST_H;
private _top = 0;

private _picH = ((_w / pixelW) / CAM_RATIO) * pixelH;
private _pic = (ctrlParent _body) ctrlCreate ["RscPicture", -1, _body];
_pic ctrlSetPosition [0, _top, _w, _picH];
_pic ctrlSetText CAM_TEXTURE;
_pic ctrlCommit 0;
[_body, [0, _top, _w, _picH], ["line"] call EFUNC(tacpad,theme), RULE_THIN] call EFUNC(tacpad,drawFrame);
[_target] call FUNC(camera);
_top = _top + _picH + _gy;

_top = [_body, _top, _w, _rowH, [
    ["1ST PERSON", {GVAR(camFirst) = true; [] call FUNC(redraw)}, [], GVAR(camFirst)],
    ["3RD PERSON", {GVAR(camFirst) = false; [] call FUNC(redraw)}, [], !GVAR(camFirst)],
    ["NVG", {GVAR(camNvg) = !GVAR(camNvg); [] call FUNC(redraw)}, [], GVAR(camNvg)]
]] call FUNC(buttons);

private _fps = GVAR(fps) getOrDefault [getPlayerUID ([_target] call FUNC(man)), -1];
_top = [_body, _top, _w, _rowH, "GRID", mapGridPosition _target] call FUNC(row);
_top = [_body, _top, _w, _rowH, "HEIGHT · HEADING", format ["%1 M · %2°", round ((getPosASL _target) # 2), round getDir _target]] call FUNC(row);
_top = [_body, _top, _w, _rowH, "SIDE · FPS", format ["%1 · %2", toUpper ([side group _target] call EFUNC(common,sideToText)), ["-", str _fps] select (_fps >= 0)]] call FUNC(row);
_top = _top + _gy;
_top = [_body, _top, _w, _rowH, [
    ["SHOW ON MAP", {params ["_t"]; [getPosVisual _t] call FUNC(centre)}, [_target]],
    ["GO TO", {params ["_t"]; ["send", player, [getPosATL _t, _t]] call FUNC(act)}, [_target]],
    ["BRING", {params ["_t"]; ["send", _t, [getPosATL player, player]] call FUNC(act)}, [_target]]
]] call FUNC(buttons);

// MARK HIM (user, 2026-12-20: "pop smoke ... 1m south of the player", "hand
// flare, or ir strobe options also").
_top = [_body, _top, _w, _rowH, format ["MARK HIM · %1 M SOUTH", MARK_SOUTH]] call FUNC(heading);
_top = [_body, _top, _w, _rowH, MARK_KINDS apply {
    [_x # 1, {params ["_kind"]; GVAR(markKind) = _kind; [] call FUNC(redraw)}, [_x # 0], (_x # 0) isEqualTo GVAR(markKind)]
}] call FUNC(buttons);
private _colours = [GVAR(markKind)] call FUNC(markColours);
if ((_colours findIf {(_x # 0) isEqualTo GVAR(markColour)}) < 0) then {GVAR(markColour) = (_colours # 0) # 0};
private _keys = _colours apply {
    [_x # 1, {params ["_colour"]; GVAR(markColour) = _colour; [] call FUNC(redraw)}, [_x # 0], (_x # 0) isEqualTo GVAR(markColour)]
};
if (count _keys > 1) then {
    _top = [_body, _top, _w, _rowH, _keys select [0, 4]] call FUNC(buttons);
    _top = [_body, _top, _w, _rowH, _keys select [4]] call FUNC(buttons);
};
[_body, _top, _w, _rowH, [
    ["POP", {params ["_t"]; ["mark", _t, [GVAR(markKind), GVAR(markColour)]] call FUNC(act)}, [_target]]
]] call FUNC(buttons);
