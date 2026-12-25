#include "script_component.hpp"
/*
 * Author: YonV
 * The layer drop-down on the map itself (user, 2026-12-24: "There needs to
 * be a drop down on screen to pick your layer. And that drop down will be
 * where you draw this marker ... only the layers you have selected in the
 * filters"): one small box at a point over a host's map, LAYER and the layer
 * everything is put on now - DRAW, DROP MARK, DROP HERE, ADD MEASURE all use
 * it (the bar's "channel", FUNC(quickState)). Pressed, the layers the player
 * may put things on and has ticked on in LAYERS open under it, in the LAYERS
 * pane's order and names (FUNC(layerChoices)); a pick sets it. When the
 * layer it was on is ticked off it falls back to the first ticked one. As
 * wide as its longest word, the one text size. Nothing to put things on, or
 * the draw tools off: no box.
 *
 * Kept on the host's display (made new each call) and drawn again when the
 * layers or the bar change (XEH_postInit).
 *
 * Arguments:
 * 0: The host's display <DISPLAY>
 * 1: Its top left [x, y], screen coordinates <ARRAY> (optional, default: where it was)
 *
 * Return Value:
 * The box's group, controlNull when there is none <CONTROL>
 *
 * Example:
 * [_display, [_x, _y]] call tacbft_draw_fnc_layerDrop
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]], ["_at", [], [[]]]];

if (isNull _display) exitWith {controlNull};
if (count _at < 2) then {_at = _display getVariable [QGVAR(layerDropAt), []]};
ctrlDelete (_display getVariable [QGVAR(layerDropGroup), controlNull]);
if (count _at < 2 || {!(missionNamespace getVariable [QGVAR(on), false])}) exitWith {controlNull};
_display setVariable [QGVAR(layerDropAt), _at];
private _hosts = uiNamespace getVariable [QGVAR(layerDropHosts), []];
if !(_display in _hosts) then {
    _hosts pushBack _display;
    uiNamespace setVariable [QGVAR(layerDropHosts), _hosts select {!isNull _x}];
};

private _choices = ([] call FUNC(layerChoices)) select {_x # 3};
if (_choices isEqualTo []) exitWith {controlNull};
private _picked = ([] call FUNC(quickState)) # 1;
if ((_choices findIf {(_x # 0) isEqualTo _picked}) < 0) then {
    _picked = (_choices # 0) # 0;
    ["channel", _picked] call FUNC(quickState);
};
private _open = uiNamespace getVariable [QGVAR(layerDropOpen), false];

([] call EFUNC(tacpad,theme)) params ["_ground", "_ink", "_accent", "_line"];
private _back = (_ground select [0, 3]) + [LAYER_DROP_ALPHA];
private _fontH = [] call EFUNC(tacpad,fontH);
private _rowH = LIST_ROW_ONE;
private _padX = LIST_PAD_X;
private _arrowH = LAYER_PICK_ARROW_K * _rowH;
private _arrowW = _arrowH * pixelW / pixelH;
private _head = format [LAYER_DROP_WORD, (_choices param [_choices findIf {(_x # 0) isEqualTo _picked}, ["", ""]]) # 1];
private _textW = _head getTextWidth [FONT_LABEL_BOLD, _fontH];
{_textW = _textW max ((_x # 1) getTextWidth [FONT_LABEL_BOLD, _fontH])} forEach _choices;
_textW = _textW * LAYER_DROP_SLACK;
private _w = _textW + 3 * _padX + _arrowW + LIST_MARK_PX * pixelW;
private _h = _rowH * (1 + ([0, count _choices] select _open));

_at params ["_gx", "_gy"];
private _group = _display ctrlCreate [QEGVAR(tacpad,bodyPlain), -1];
_group ctrlSetPosition [_gx, _gy, _w, _h];
_group ctrlCommit 0;
_display setVariable [QGVAR(layerDropGroup), _group];

// The box: LAYER and the layer, the arrow.
[_group, [0, 0, _w, _rowH], _back] call EFUNC(tacpad,drawFill);
[_group, [0, 0, _w, _rowH], _ink, RULE_THIN] call EFUNC(tacpad,drawFrame);
[_group, [_padX, 0, _w - 3 * _padX - _arrowW, _rowH], _head, _ink, TEXT_BODY, true, "left", false, "", false] call EFUNC(tacpad,drawText);
[_group, [_w - _padX - _arrowW, (_rowH - _arrowH) / 2, _arrowH], [LAYER_PICK_ARROW, LAYER_PICK_ARROW_OPEN] select _open, _ink] call EFUNC(tacpad,drawIcon);
[_group, [0, 0, _w, _rowH], {
    params ["_ctrl"];
    uiNamespace setVariable [QGVAR(layerDropOpen), !(uiNamespace getVariable [QGVAR(layerDropOpen), false])];
    // Next frame: drawing it again deletes this button.
    [{[_this] call FUNC(layerDrop)}, ctrlParent _ctrl] call CBA_fnc_execNextFrame;
}] call EFUNC(tacpad,drawHit);
if (!_open) exitWith {_group};

// The list: the picked one barred in the accent and bold.
{
    _x params ["_id", "_name"];
    private _rowY = (_forEachIndex + 1) * _rowH;
    private _lit = _id isEqualTo _picked;
    [_group, [0, _rowY, _w, _rowH], _back] call EFUNC(tacpad,drawFill);
    if (_lit) then {[_group, [0, _rowY, LIST_MARK_PX * pixelW, _rowH], _accent] call EFUNC(tacpad,drawFill)};
    [_group, [_padX + LIST_MARK_PX * pixelW, _rowY, _w - 2 * _padX - LIST_MARK_PX * pixelW, _rowH], _name, _ink, TEXT_BODY, _lit, "left", false, "", false] call EFUNC(tacpad,drawText);
    [_group, [0, _rowY + _rowH - RULE_THIN * pixelH, _w, RULE_THIN * pixelH], _line] call EFUNC(tacpad,drawFill);
    private _hit = [_group, [0, _rowY, _w, _rowH], {
        params ["_ctrl"];
        ["channel", _ctrl getVariable [QGVAR(quick), ""]] call FUNC(quickState);
        uiNamespace setVariable [QGVAR(layerDropOpen), false];
        [{[_this] call FUNC(layerDrop)}, ctrlParent _ctrl] call CBA_fnc_execNextFrame;
        // The panels that show the layer (DRAW ON LAYER, MARKS) with it.
        [] call FUNC(barRedraw);
    }] call EFUNC(tacpad,drawHit);
    _hit setVariable [QGVAR(quick), _id];
} forEach _choices;
_group
