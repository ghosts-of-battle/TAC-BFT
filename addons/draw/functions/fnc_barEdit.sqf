#include "script_component.hpp"
/*
 * Author: YonV
 * A text box in the bar, outlined, with a hint under it until something is
 * typed; every key keeps the text in the state, so a redraw never loses it.
 * Enter places (FUNC(barPlace)) when asked to, or runs the code given. The
 * Enter is the box's own handler, kept on the box (QGVAR(onEnter)) for a
 * host whose screen takes Enter first (the ATAK, tacbft_atak_fnc_keyDown);
 * once a frame, whichever runs it.
 *
 * Arguments:
 * 0: Body <CONTROL>
 * 1: Rectangle [x, y, w, h] <ARRAY>
 * 2: State key <STRING>
 * 3: Hint <STRING>
 * 4: Most characters <NUMBER>
 * 5: Enter places <BOOL>, or what Enter runs a frame later <CODE> (optional, default false)
 *
 * Return Value:
 * The box <CONTROL>
 *
 * Example:
 * [_body, _rect, "text", "TEXT", TEXT_MAX, true] call tacbft_draw_fnc_barEdit
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_rect", [], [[]], 4], ["_key", "", [""]], ["_hint", "", [""]], ["_max", TEXT_MAX, [0]], ["_enter", false, [false, {}]]];

([] call EFUNC(tacpad,theme)) params ["", "_ink", "", "_line"];
private _dim = ["dim"] call EFUNC(tacpad,theme);
private _pad = PAD * HOST_W;
_rect params ["_x0", "_y0", "_w", "_h"];
[_body, _rect, _line, RULE_THIN] call EFUNC(tacpad,drawFrame);
private _typed = ([] call FUNC(barState)) getOrDefault [_key, ""];
if !(_typed isEqualType "") then {_typed = str _typed};
private _inner = [_x0 + _pad, _y0, _w - 2 * _pad, _h];
private _hintCtrl = [_body, _inner, _hint, _dim, TEXT_LABEL] call EFUNC(tacpad,drawText);
_hintCtrl ctrlShow (_typed isEqualTo "");
private _box = (ctrlParent _body) ctrlCreate [QEGVAR(tacpad,input), -1, _body];
_box ctrlSetPosition _inner;
_box ctrlSetBackgroundColor [0, 0, 0, 0];
_box ctrlSetTextColor _ink;
_box ctrlSetFontHeight ([] call EFUNC(tacpad,fontH));
_box ctrlSetText _typed;
_box ctrlCommit 0;
_box setVariable [QGVAR(hint), _hintCtrl];
_box setVariable [QGVAR(key), _key];
_box setVariable [QGVAR(max), _max];
_box ctrlAddEventHandler ["KeyUp", {
    params ["_ctrl"];
    private _text = (ctrlText _ctrl) select [0, _ctrl getVariable [QGVAR(max), TEXT_MAX]];
    ([] call FUNC(barState)) set [_ctrl getVariable [QGVAR(key), ""], _text];
    (_ctrl getVariable [QGVAR(hint), controlNull]) ctrlShow (_text isEqualTo "");
    false
}];
if (_enter isEqualTo true) then {_enter = {[] call FUNC(barPlace)}};
if (_enter isEqualType {}) then {
    _box setVariable [QGVAR(enterCode), _enter];
    _box setVariable [QGVAR(onEnter), {
        params ["_ctrl", "_key"];
        if !(_key in [KEY_ENTER, KEY_NUMPAD_ENTER]) exitWith {false};
        if ((_ctrl getVariable [QGVAR(enterFrame), -1]) isEqualTo diag_frameNo) exitWith {true};
        _ctrl setVariable [QGVAR(enterFrame), diag_frameNo];
        ([] call FUNC(barState)) set [_ctrl getVariable [QGVAR(key), ""], (ctrlText _ctrl) select [0, _ctrl getVariable [QGVAR(max), TEXT_MAX]]];
        (_ctrl getVariable [QGVAR(enterCode), {}]) call CBA_fnc_execNextFrame;
        true
    }];
    _box ctrlAddEventHandler ["KeyDown", {_this call ((_this select 0) getVariable [QGVAR(onEnter), {false}])}];
};
_box
