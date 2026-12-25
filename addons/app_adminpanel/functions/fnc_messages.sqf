#include "script_component.hpp"
/*
 * Author: YonV
 * The message box: who it goes to (an admin picks ALL, ADMINS or the man he
 * picked; anyone else writes to the admins), the line, SEND, and the history,
 * newest first. The admin panel's MESSAGES page and the player's own box both
 * draw it.
 *
 * Arguments:
 * 0: Body <CONTROL>
 * 1: Width <NUMBER>
 * 2: Row height <NUMBER>
 * 3: Drawn for an admin <BOOL>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_body, _w, _rowH, true] call tacbft_app_adminpanel_fnc_messages
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_w", 0, [0]], ["_rowH", 0, [0]], ["_admin", false, [false]]];

private _top = 0;
private _dim = ["dim"] call EFUNC(tacpad,theme);
if (_admin) then {
    private _man = [GVAR(target)] call FUNC(man);
    private _keys = [
        ["ALL", {GVAR(msgTo) = MSG_TO_ALL; [] call FUNC(redraw)}, [], GVAR(msgTo) isEqualTo MSG_TO_ALL],
        ["ADMINS", {GVAR(msgTo) = MSG_TO_ADMINS; [] call FUNC(redraw)}, [], GVAR(msgTo) isEqualTo MSG_TO_ADMINS]
    ];
    if (isPlayer _man) then {
        _keys pushBack [toUpper name _man, {params ["_uid"]; GVAR(msgTo) = _uid; [] call FUNC(redraw)}, [getPlayerUID _man], GVAR(msgTo) isEqualTo getPlayerUID _man];
    };
    _top = [_body, _top, _w, _rowH, _keys] call FUNC(buttons);
} else {
    GVAR(msgTo) = MSG_TO_ADMINS;
    _top = [_body, _top, _w, _rowH, "TO THE ADMINS"] call FUNC(heading);
};

private _box = (ctrlParent _body) ctrlCreate [QEGVAR(tacpad,input), -1, _body];
_box ctrlSetPosition [0, _top, _w, _rowH];
_box ctrlSetFontHeight ([] call EFUNC(tacpad,fontH));
_box ctrlSetTextColor (["ink"] call EFUNC(tacpad,theme));
_box ctrlSetText GVAR(msgText);
_box ctrlCommit 0;
[_body, [0, _top, _w, _rowH], ["line"] call EFUNC(tacpad,theme), RULE_THIN] call EFUNC(tacpad,drawFrame);
_box ctrlAddEventHandler ["KeyUp", {GVAR(msgText) = ctrlText (_this # 0)}];
_top = _top + _rowH + PAD * HOST_H;
_top = [_body, _top, _w, _rowH, [["SEND", {[] call FUNC(msgSend)}]]] call FUNC(buttons);

_top = [_body, _top, _w, _rowH, "HISTORY"] call FUNC(heading);
{
    _x params ["_at", "_from", "_to", "_text"];
    [_body, [0, _top, _w, _rowH], format ["%1 %2 > %3", _at, toUpper _from, toUpper _to], _dim, TEXT_LABEL, true] call EFUNC(tacpad,drawText);
    _top = _top + _rowH;
    [_body, [0, _top, _w, _rowH], _text, ["ink"] call EFUNC(tacpad,theme), TEXT_BODY] call EFUNC(tacpad,drawText);
    _top = _top + _rowH + PAD * HOST_H;
} forEach GVAR(messages);
