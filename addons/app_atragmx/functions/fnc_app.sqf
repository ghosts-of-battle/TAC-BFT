#include "script_component.hpp"
/*
 * Author: YonV
 * ATRAGMX (docs/new/DESIGN_OS.md 7.0, O35): one firing solution for the
 * weapon in hand, on ATragMX's solver (FUNC(solve)). Type the range, the
 * wind and its o'clock, the target's speed; SOLVE or Enter in a box:
 *
 *     WEAPON NAME
 *     AMMO   ZERO 300 M   MV 880 M/S   15 C
 *     RANGE M | WIND M/S | FROM O'CLOCK | TARGET M/S      SOLVE
 *     ELEV MIL   WIND MIL   LEAD MIL   TOF S   VEL M/S
 *
 * Arguments:
 * 0: Map display <DISPLAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["atragmx", [], true] call tacbft_tacpad_fnc_openApp
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]]];

if (isNull _display) exitWith {};
([_display, APP_TITLE, APP_W, APP_H, false] call EFUNC(tacpad,appFrame)) params ["", "_body"];
if (isNull _body) exitWith {};

([] call EFUNC(tacpad,theme)) params ["", "_ink", "_accent", "_line"];
private _muted = ["muted"] call EFUNC(tacpad,theme);
(ctrlPosition _body) params ["", "", "_w"];
private _pad = PAD * HOST_W;
private _padY = PAD * HOST_H;
private _rowH = ([TEXT_BODY] call EFUNC(tacpad,textH)) + 2 * _padY;
private _y = _padY;

GVAR(inputs) params ["_range", "_wind", "_clock", "_speed"];
private _solution = [player, _range, _wind, _clock, _speed] call FUNC(solve);
private _gun = [player] call EFUNC(app_rangecard,gunData);
if (count _gun isEqualTo 0) exitWith {
    [_body, [_pad, _y, _w - 2 * _pad, _rowH], NO_WEAPON, _muted, TEXT_TITLE, true, "left", true] call EFUNC(tacpad,drawText);
};
[_body, [_pad, _y, _w - 2 * _pad, _rowH], toUpper (_gun get "name"), _ink, TEXT_TITLE, true, "left", false, "", true] call EFUNC(tacpad,drawText);
_y = _y + _rowH;
[_body, [_pad, _y, _w - 2 * _pad, _rowH], format [INFO_FORMAT, _gun get "ammo", round (_gun get "zero"), round (_gun get "mv"), SOLVE_TEMPERATURE],
    _muted, TEXT_LABEL, false, "left", false, FONT_MONO, true] call EFUNC(tacpad,drawText);
_y = _y + _rowH + _padY;

// The inputs: a label over a box each, SOLVE at the end. A box keeps what is
// typed in GVAR(inputs) as it is typed; Enter solves.
private _cellW = (_w - _pad) / (count INPUTS + 1);
{
    private _cellX = _pad + _forEachIndex * _cellW;
    [_body, [_cellX, _y, _cellW - _pad, _rowH], _x, _muted, TEXT_LABEL, true, "left", true] call EFUNC(tacpad,drawText);
    private _box = _display ctrlCreate [QEGVAR(tacpad,input), -1, _body];
    _box ctrlSetPosition [_cellX, _y + _rowH, _cellW - _pad, _rowH];
    _box ctrlSetFontHeight ([] call EFUNC(tacpad,fontH));
    _box ctrlSetText str (GVAR(inputs) # _forEachIndex);
    _box ctrlSetTextColor _ink;
    _box ctrlCommit 0;
    _box setVariable [QGVAR(slot), _forEachIndex];
    [_body, [_cellX, _y + _rowH, _cellW - _pad, _rowH], _line, RULE_THIN] call EFUNC(tacpad,drawFrame);
    _box ctrlAddEventHandler ["KeyUp", {
        params ["_box"];
        GVAR(inputs) set [_box getVariable [QGVAR(slot), 0], parseNumber ctrlText _box];
    }];
    _box ctrlAddEventHandler ["KeyDown", {
        params ["", "_key"];
        if !(_key in [KEY_ENTER, KEY_NUM_ENTER]) exitWith {false};
        [{[APP_ID, [], true] call EFUNC(tacpad,openApp)}] call CBA_fnc_execNextFrame;
        true
    }];
} forEach INPUTS;
[_body, [_pad + count INPUTS * _cellW, _y + _rowH, _cellW - _pad, _rowH], SOLVE_WORD, "fill", {
    [{[APP_ID, [], true] call EFUNC(tacpad,openApp)}] call CBA_fnc_execNextFrame;
}] call EFUNC(tacpad_apps,appPageButton);
_y = _y + 2 * _rowH + 2 * _padY;

// The solution.
if (_solution isEqualTo []) exitWith {
    [_body, [_pad, _y, _w - 2 * _pad, _rowH], NO_RANGE, _muted, TEXT_TITLE, true, "left", true] call EFUNC(tacpad,drawText);
};
_solution params ["", "_elevation", "_windage", "_lead", "_tof", "_velocity"];
private _colW = (_w - 2 * _pad) / count RESULTS;
private _bigH = ([TEXT_DISPLAY] call EFUNC(tacpad,textH)) + 2 * _padY;
{
    [_body, [_pad + _forEachIndex * _colW, _y, _colW, _rowH], _x, _muted, TEXT_LABEL, true, "right", true] call EFUNC(tacpad,drawText);
} forEach RESULTS;
_y = _y + _rowH;
{
    [_body, [_pad + _forEachIndex * _colW, _y, _colW, _bigH], _x, [_ink, _accent] select (_forEachIndex isEqualTo 0), TEXT_DISPLAY, true, "right", false, FONT_MONO, true] call EFUNC(tacpad,drawText);
} forEach [_elevation toFixed 1, _windage toFixed 1, _lead toFixed 1, _tof toFixed 2, str round _velocity];
