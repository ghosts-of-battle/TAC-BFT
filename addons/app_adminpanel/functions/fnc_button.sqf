#include "script_component.hpp"
/*
 * Author: YonV
 * One button: an outline, its word, and the press. An "on" button is filled.
 *
 * Arguments:
 * 0: Parent <CONTROL>
 * 1: Position [x, y, w, h] <ARRAY>
 * 2: Label <STRING>
 * 3: Called with its data when pressed <CODE>
 * 4: Data <ANY> (optional, default [])
 * 5: On <BOOL> (optional, default false)
 * 6: Colour of the word, [] for the theme's <ARRAY> (optional, default [])
 *
 * Return Value:
 * The press <CONTROL>
 *
 * Example:
 * [_body, _rect, "HEAL ALL", {["healAll"] call FUNC(act)}] call tacbft_app_adminpanel_fnc_button
 *
 * Public: No
 */

params [
    ["_parent", controlNull, [controlNull]],
    ["_rect", [0, 0, 0, 0], [[]], 4],
    ["_label", "", [""]],
    ["_code", {}, [{}]],
    ["_data", []],
    ["_on", false, [false]],
    ["_rgba", [], [[]]]
];

private _ink = ["ink"] call EFUNC(tacpad,theme);
private _ground = ["ground"] call EFUNC(tacpad,theme);
if (_rgba isEqualTo []) then {_rgba = [_ink, _ground] select _on};

if (_on) then {[_parent, _rect, _ink] call EFUNC(tacpad,drawFill)};
[_parent, _rect, ["line"] call EFUNC(tacpad,theme), RULE_THIN] call EFUNC(tacpad,drawFrame);
[_parent, _rect, _label, _rgba, TEXT_BODY, true, "center"] call EFUNC(tacpad,drawText);
private _hit = [_parent, _rect, {
    params ["_ctrl"];
    (_ctrl getVariable [QGVAR(data), []]) call (_ctrl getVariable [QGVAR(run), {}]);
}] call EFUNC(tacpad,drawHit);
_hit setVariable [QGVAR(run), _code];
_hit setVariable [QGVAR(data), _data];
_hit
