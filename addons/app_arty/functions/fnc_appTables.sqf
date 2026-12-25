#include "script_component.hpp"
/*
 * Author: YonV
 * ARTY's RANGE TABLES tab (docs/new/DESIGN_OS.md 7.0, O35): the range table of
 * the gun the calculator uses (FUNC(gun)), on ACE's artillery solver. The
 * charges along the top, the picked one's table under them:
 *
 *     RANGE M   LOW MIL   TOF   HIGH MIL   TOF
 *
 * The page scrolls (Up / Down).
 *
 * Arguments:
 * 0: The tab's scrolling page <CONTROL>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_pane] call tacbft_app_arty_fnc_appTables
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]]];

if (isNull _body) exitWith {};

([] call EFUNC(tacpad,theme)) params ["", "_ink", "_accent"];
private _muted = ["muted"] call EFUNC(tacpad,theme);
(ctrlPosition _body) params ["", "", "_w"];
_w = _w - ([] call EFUNC(tacpad,scrollW));
private _pad = PAD * HOST_W;
private _padY = PAD * HOST_H;
private _rowH = ([TEXT_BODY] call EFUNC(tacpad,textH)) + 2 * _padY;
private _y = _padY;

private _gun = [] call FUNC(gun);
if (isNull _gun) exitWith {
    [_body, [_pad, _y, _w - 2 * _pad, _rowH], NO_GUN, _muted, TEXT_TITLE, true, "left", true] call EFUNC(tacpad,drawText);
};
[_body, [_pad, _y, _w - 2 * _pad, _rowH], toUpper getText (configOf _gun >> "displayName"), _ink, TEXT_TITLE, true, "left", false, "", true] call EFUNC(tacpad,drawText);
_y = _y + _rowH + _padY;

private _table = [_gun] call FUNC(table);
if (_table isEqualTo []) exitWith {
    [_body, [_pad, _y, _w - 2 * _pad, _rowH], NO_TABLE, _muted, TEXT_TITLE, true, "left", true] call EFUNC(tacpad,drawText);
};

// The charges.
GVAR(charge) = (GVAR(charge) max 0) min (count _table - 1);
private _cellW = (_w - _pad) / (count _table min CHARGES_PER_ROW);
{
    _x params ["_label", "_mv"];
    [_body, [_pad + (_forEachIndex mod CHARGES_PER_ROW) * _cellW, _y + floor (_forEachIndex / CHARGES_PER_ROW) * (_rowH + _padY), _cellW - _pad, _rowH],
        format [CHARGE_FORMAT, _label, _mv], ["line", "fill"] select (_forEachIndex isEqualTo GVAR(charge)), {
        params ["_ctrl"];
        GVAR(charge) = _ctrl getVariable [QEGVAR(tacpad_apps,pageData), 0];
        [{[APP_ID, [], true] call EFUNC(tacpad,openApp)}] call CBA_fnc_execNextFrame;
    }, _forEachIndex] call EFUNC(tacpad_apps,appPageButton);
} forEach _table;
_y = _y + (ceil (count _table / CHARGES_PER_ROW)) * (_rowH + _padY) + _padY;

// The table.
private _colW = (_w - 2 * _pad) / count COLUMNS;
{
    [_body, [_pad + _forEachIndex * _colW, _y, _colW, _rowH], _x, _muted, TEXT_LABEL, true, "right", true] call EFUNC(tacpad,drawText);
} forEach COLUMNS;
private _top = _y + _rowH;
private _fnc_cell = {
    params ["_value", "_decimals"];
    [_value toFixed _decimals, NOT_REACHED] select (_value <= 0)
};
{
    _x params ["_range", "_lowEl", "_lowTof", "_highEl", "_highTof"];
    private _rowY = _top + _forEachIndex * _rowH;
    private _cells = [str _range, [_lowEl, 0] call _fnc_cell, [_lowTof, 1] call _fnc_cell, [_highEl, 0] call _fnc_cell, [_highTof, 1] call _fnc_cell];
    {
        [_body, [_pad + _forEachIndex * _colW, _rowY, _colW, _rowH], _x, [_ink, _accent] select (_forEachIndex isEqualTo 0), TEXT_BODY, false, "right", false, FONT_MONO] call EFUNC(tacpad,drawText);
    } forEach _cells;
} forEach ((_table # GVAR(charge)) # 2);
