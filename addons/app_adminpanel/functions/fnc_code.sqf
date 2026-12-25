#include "script_component.hpp"
/*
 * Author: YonV
 * The code box under the map: what a press on the map does, where the code
 * runs (SERVER, LOCAL, or REMOTE on the man picked) and RUN, the earlier runs
 * (PREV, NEXT), COPY and CLEAR, the code, and its last answers.
 *
 * Arguments:
 * 0: The pane <CONTROL>
 * 1: Row height <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_pane, _rowH] call tacbft_app_adminpanel_fnc_code
 *
 * Public: No
 */

params [["_pane", controlNull, [controlNull]], ["_rowH", 0, [0]]];

(ctrlPosition _pane) params ["", "", "_pw"];
private _pad = PAD * HOST_W;
private _gy = PAD * HOST_H;
private _dim = ["dim"] call EFUNC(tacpad,theme);
private _w = _pw - 2 * _pad;
private _body = [_pane, [_pad, _gy, _w, CODE_ROWS * (_rowH + _gy)]] call FUNC(body);
_w = _w - ([] call EFUNC(tacpad,scrollW));

[_body, [0, 0, _w, _rowH], "PRESS A MAN: PICK HIM · SHIFT: SEND HIM THERE · SHIFT + CTRL: HIS GROUP · ALT: GO TO HIM", _dim, TEXT_LABEL] call EFUNC(tacpad,drawText);
private _top = _rowH + _gy;
// What the box is (user, 2026-12-20: "label so folks know its code").
[_body, [0, _top, _w, _rowH], CODE_TITLE, ["ink"] call EFUNC(tacpad,theme), TEXT_LABEL, true] call EFUNC(tacpad,drawText);
_top = _top + _rowH;

private _man = [GVAR(target)] call FUNC(man);
private _keys = CODE_TARGETS apply {
    _x params ["_id", "_word"];
    if (_id isEqualTo "remote" && {isPlayer _man}) then {_word = format ["%1: %2", _word, toUpper name _man]};
    [_word, {params ["_id"]; GVAR(codeTarget) = _id; [] call FUNC(redraw)}, [_id], _id isEqualTo GVAR(codeTarget)]
};
_keys pushBack ["RUN", {[] call FUNC(codeRun)}];
_top = [_body, _top, _w, _rowH, _keys] call FUNC(buttons);
_top = [_body, _top, _w, _rowH, [
    ["< PREV", {[-1] call FUNC(codeHistory)}],
    ["NEXT >", {[1] call FUNC(codeHistory)}],
    ["COPY", {
        copyToClipboard GVAR(code);
        [NOTE_TITLE, "Copied.", RGBA_GOOD] call EFUNC(notify,notify);
    }],
    ["CLEAR", {GVAR(code) = ""; GVAR(log) = []; [] call FUNC(redraw)}]
]] call FUNC(buttons);

private _editH = 2 * _rowH;
private _box = (ctrlParent _body) ctrlCreate [QEGVAR(tacpad,inputMulti), -1, _body];
_box ctrlSetPosition [0, _top, _w, _editH];
_box ctrlSetFontHeight ([] call EFUNC(tacpad,fontH));
_box ctrlSetFont FONT_MONO;
_box ctrlSetTextColor (["ink"] call EFUNC(tacpad,theme));
_box ctrlSetText GVAR(code);
_box ctrlCommit 0;
[_body, [0, _top, _w, _editH], ["line"] call EFUNC(tacpad,theme), RULE_THIN] call EFUNC(tacpad,drawFrame);
_box ctrlAddEventHandler ["KeyUp", {GVAR(code) = ctrlText (_this # 0)}];
_top = _top + _editH + _gy;

private _lines = GVAR(log) select [0, CODE_LOG_SHOWN];
if (_lines isEqualTo []) then {_lines = [["", "", "NOTHING RUN YET"]]};
{
    _x params ["_at", "_where", "_text"];
    private _line = [format ["RETURN · %1 %2 > %3", _where, _at, _text], _text] select (_where isEqualTo "");
    [_body, [0, _top, _w, _rowH], _line, _dim, TEXT_BODY, false, "left", false, FONT_MONO] call EFUNC(tacpad,drawText);
    _top = _top + _rowH;
} forEach _lines;
