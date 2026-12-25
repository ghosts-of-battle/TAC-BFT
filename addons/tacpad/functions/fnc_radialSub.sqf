#include "script_component.hpp"
/*
 * Author: YonV
 * An item's choices beside its segment of the radial wheel (user, 2026-12-24:
 * "mousing over that button should open up into a couple of choices that are
 * relevant. Call for Fire, CAS, LZ"): a short list of names, one row a choice,
 * just outside the ring in the segment's direction and kept inside the map.
 * The mouse on a row lights it and names it in the tapped-point box; a press
 * on one closes the wheel and runs it with the wheel's context. A disabled
 * choice is faded and does nothing.
 *
 * Called with the segment under the mouse (FUNC(radialHover)) and on a press
 * on an item with choices (FUNC(radialOpen)): the same segment leaves the list
 * as it is, another takes it down and opens that one's if it has any, none
 * (-1, the mouse off the ring on its way to the list) leaves it up.
 *
 * Arguments:
 * 0: The wheel's group <CONTROL>
 * 1: Segment index, -1 for none <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_group, 2] call tacbft_tacpad_fnc_radialSub
 *
 * Public: No
 */

params [["_group", controlNull, [controlNull]], ["_index", -1, [0]]];

if (isNull _group || _index < 0) exitWith {};
if (_index isEqualTo (_group getVariable [QGVAR(radialSubFor), -1])) exitWith {};
{ctrlDelete _x} forEach (_group getVariable [QGVAR(radialSubCtrls), []]);
_group setVariable [QGVAR(radialSubCtrls), []];
_group setVariable [QGVAR(radialSubFor), -1];

private _items = _group getVariable [QGVAR(radialItems), []];
private _choices = (_items param [_index, []]) param [5, []];
if (_choices isEqualTo []) exitWith {};
_group setVariable [QGVAR(radialSubFor), _index];

private _scale = GVAR(uiScale);
private _gapX = RADIAL_GAP_PX * pixelW * _scale;
private _gapY = RADIAL_GAP_PX * pixelH * _scale;
private _padX = _gapX / 2;
(ctrlPosition _group) params ["_gx", "_gy", "_gw", "_gh"];
(_group getVariable [QGVAR(radialCentre), [0, 0]]) params ["_sx", "_sy"];
private _cx = _sx - _gx;
private _cy = _sy - _gy;

// A row: the box's row, a little taller to be pressed; the list as wide as its
// longest name (FUNC(radialTextW)).
private _rowH = (_group getVariable [QGVAR(radialRowH), [RADIAL_TEXT] call FUNC(textH)]) * RADIAL_SUB_ROW_K;
private _need = 0;
{_need = _need max ([_x param [0, ""], true] call FUNC(radialTextW))} forEach _choices;
private _w = (_need + 2 * _padX) min (_gw - 2 * _gapX);
private _h = _rowH * count _choices;

// Out from the ring along the segment's middle: to the right of that point on
// the right half, to its left on the left, centred at the top and the foot;
// below it on the lower half, above on the upper, centred at the sides.
private _angle = -90 + _index * 360 / count _items;
private _reach = (RADIAL_OUTER_PX + RADIAL_SLACK_PX) * _scale;
private _ax = _cx + _reach * pixelW * cos _angle;
private _ay = _cy + _reach * pixelH * sin _angle;
private _lx = switch (true) do {
    case (cos _angle > RADIAL_SUB_SIDE): {_ax};
    case (cos _angle < -RADIAL_SUB_SIDE): {_ax - _w};
    default {_ax - _w / 2};
};
private _ly = switch (true) do {
    case (sin _angle > RADIAL_SUB_SIDE): {_ay};
    case (sin _angle < -RADIAL_SUB_SIDE): {_ay - _h};
    default {_ay - _h / 2};
};
_lx = (_lx max _gapX) min (_gw - _gapX - _w);
_ly = (_ly max _gapY) min (_gh - _gapY - _h);

private _made = [[_group, [_lx, _ly, _w, _h], RADIAL_BOX_COLOUR] call FUNC(drawFill)];
{
    _x params [["_label", "", [""]], ["_code", {}, [{}]], ["_enabled", true, [false]]];
    private _rowY = _ly + _forEachIndex * _rowH;
    if (_forEachIndex > 0) then {
        _made pushBack ([_group, [_lx + _padX, _rowY, _w - 2 * _padX, RULE_THIN * pixelH], RADIAL_BOX_RULE] call FUNC(drawFill));
    };
    _made pushBack ([_group, [_lx + _padX, _rowY, _w - 2 * _padX, _rowH], _label, [RADIAL_BOX_DIM, RADIAL_BOX_INK] select _enabled, RADIAL_TEXT, true, "left", false, "", false] call FUNC(drawText));
    // The press, over the row and after its words, so on top of the wheel's
    // own press control (FUNC(drawHit)).
    private _hit = [_group, [_lx, _rowY, _w, _rowH], {
        params ["_hit"];
        if !(_hit getVariable [QGVAR(radialSubOn), false]) exitWith {};
        private _group = ctrlParentControlsGroup _hit;
        [{
            params ["_code", "_context"];
            [] call FUNC(radialClose);
            [_context] call _code;
        }, [_hit getVariable [QGVAR(radialSubCode), {}], _group getVariable [QGVAR(radialContext), createHashMap]]] call CBA_fnc_execNextFrame;
    }] call FUNC(drawHit);
    _hit setVariable [QGVAR(radialSubCode), _code];
    _hit setVariable [QGVAR(radialSubOn), _enabled];
    _hit setVariable [QGVAR(radialSubLabel), _label];
    // Named in the box's last row while the mouse is on it.
    _hit ctrlAddEventHandler ["MouseEnter", {
        params ["_hit"];
        private _group = ctrlParentControlsGroup _hit;
        [_group getVariable [QGVAR(radialName), controlNull], _hit getVariable [QGVAR(radialSubLabel), ""], [RADIAL_BOX_DIM, RADIAL_BOX_INK] select (_hit getVariable [QGVAR(radialSubOn), false]), RADIAL_TEXT, true, "left", false, "", false] call FUNC(retext);
    }];
    _made pushBack _hit;
} forEach _choices;
_group setVariable [QGVAR(radialSubCtrls), _made];
