#include "script_component.hpp"
/*
 * Author: YonV
 * The LOG app as MAP FIRST's SIDE pane (docs/new/PLAN_ATAK_STYLE.md steps 13
 * and 15). MAP FIRST shows no shell panels, so the docked reader's LOG view
 * (FUNC(openLog)) has nowhere to go there; the notices log is drawn in the
 * pane instead, newest first. A notice filed with a grid can be picked: it is
 * ringed on the map with range and bearing from you (GVAR(logPick), the LOG
 * layer - tacbft_tacpad_fnc_registerPaneLayer).
 *
 * Arguments:
 * 0: Host display <DISPLAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_display] call tacbft_tacpad_apps_fnc_appLogPane
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]]];

([_display, "LOG", 0.34, 0.56, true] call EFUNC(tacpad,appFrame)) params ["", "_body"];
if (isNull _body) exitWith {};

private _w = ((ctrlPosition _body) select 2) - ([] call EFUNC(tacpad,scrollW));
private _rowH = ROW_H * EGVAR(tacpad,textScale) * EGVAR(tacpad,uiScale) * HOST_H;
private _pad = PAD * HOST_W;
private _ink = ["ink"] call EFUNC(tacpad,theme);
private _dim = ["dim"] call EFUNC(tacpad,theme);
private _gridW = _w * LOG_PANE_GRID_K;
private _hist = missionNamespace getVariable [QEGVAR(notify,history), []];
private _rowY = 0;

if (_hist isEqualTo []) exitWith {
    [_body, [_pad, _rowY, _w - 2 * _pad, _rowH], "NOTHING LOGGED", _dim, TEXT_BODY, true] call EFUNC(tacpad,drawText);
};
private _picked = GVAR(logPick) param [0, []];
for "_k" from (count _hist - 1) to 0 step -1 do {
    (_hist select _k) params ["_title", "_text", "", ["_time", 0], ["_pos", []]];
    private _on = _pos isNotEqualTo [] && _pos isEqualTo _picked;
    if (_on) then {[_body, [0, _rowY, _w, _rowH * 2], _ink, RULE_THIN] call EFUNC(tacpad,drawFrame)};
    [_body, [_pad, _rowY, _w - _gridW - 2 * _pad, _rowH], toUpper _title, _ink, TEXT_BODY, true, "left", false, "", true] call EFUNC(tacpad,drawText);
    private _right = if (_pos isEqualTo []) then {
        format ["%1m", round ((time - _time) / 60)]
    } else {
        if (isNil QEFUNC(devices,overlayGrid)) then {mapGridPosition _pos} else {[_pos] call EFUNC(devices,overlayGrid)}
    };
    [_body, [_w - _gridW - _pad, _rowY, _gridW, _rowH], _right, [_dim, _ink] select (_pos isNotEqualTo []), TEXT_BODY, false, "right"] call EFUNC(tacpad,drawText);
    [_body, [_pad, _rowY + _rowH, _w - 2 * _pad, _rowH], _text, _dim, TEXT_BODY, false, "left", false, "", true] call EFUNC(tacpad,drawText);
    if (_pos isNotEqualTo []) then {
        private _hit = [_body, [0, _rowY, _w, _rowH * 2], {
            params ["_ctrl"];
            GVAR(logPick) = _ctrl getVariable [QGVAR(logPick), []];
            {[LOG_APP] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
        }] call EFUNC(tacpad,drawHit);
        _hit setVariable [QGVAR(logPick), [_pos, toUpper _title]];
    };
    _rowY = _rowY + _rowH * 2;
};
