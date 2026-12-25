#include "script_component.hpp"
/*
 * Author: YonV
 * The ADMINS page: every player here with his Steam id and whether he is an
 * admin. Who is one is set in Addon Options by Steam id (tacbft_common_admins),
 * so the ids can be copied from here.
 *
 * Arguments:
 * 0: Settings body <CONTROL>
 * 1: The page's room [x, y, w, h] <ARRAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_body, _rect] call tacbft_app_admin_fnc_pageAdmins
 *
 * Public: No
 */

params [["_body", controlNull, [controlNull]], ["_rect", [0, 0, 0, 0], [[]], 4]];
_rect params ["_x0", "_y0", "_w", "_h"];

private _ink = ["ink"] call EFUNC(tacpad,theme);
private _line = ["line"] call EFUNC(tacpad,theme);
private _dim = ["dim"] call EFUNC(tacpad,theme);
private _pad = PAD * HOST_W;
private _rowH = ROW_H_SCREEN * ADMIN_ROW_K;
private _display = ctrlParent _body;

{
    [_body, [_x0 + _pad, _y0 + _forEachIndex * _rowH, _w - 2 * _pad, _rowH], _x, _dim, ADMIN_TEXT, false, "left", false, "", true] call EFUNC(tacpad,drawText);
} forEach ADMINS_HOW;
private _top = _y0 + count ADMINS_HOW * _rowH;

private _pane = _display ctrlCreate [QEGVAR(tacpad,body), -1, _body];
_pane ctrlSetPosition [_x0, _top, _w, _y0 + _h - _top];
_pane ctrlCommit 0;
uiNamespace setVariable [QGVAR(listPane), _pane];

private _full = missionNamespace getVariable [QEGVAR(common,adminList), []];
private _people = allPlayers select {!(_x isKindOf "HeadlessClient_F")} apply {[name _x, getPlayerUID _x, _x getVariable [QEGVAR(common,isAdmin), false]]};
_people sort true;

private _rowW = _w - 2 * _pad - ([] call EFUNC(tacpad,scrollW));
{
    _x params ["_name", "_uid", "_is"];
    private _y = _forEachIndex * _rowH;
    private _level = ["-", "ADMIN"] select (_is || {_uid in _full});
    [_pane, [_pad, _y, _rowW * ADMINS_NAME_W, _rowH], _name, _ink, ADMIN_TEXT, true, "left", false, "", true] call EFUNC(tacpad,drawText);
    private _box = _display ctrlCreate [QEGVAR(tacpad,input), -1, _pane];
    _box ctrlSetPosition [_pad + _rowW * ADMINS_NAME_W, _y, _rowW * ADMINS_ID_W, _rowH];
    _box ctrlSetBackgroundColor [0, 0, 0, 0];
    _box ctrlSetTextColor _ink;
    _box ctrlSetFontHeight ([] call EFUNC(tacpad,fontH));
    _box ctrlSetText _uid;
    _box ctrlSetTooltip "Click, Ctrl+A, Ctrl+C";
    _box ctrlCommit 0;
    [_pane, [_pad + _rowW * (ADMINS_NAME_W + ADMINS_ID_W), _y, _rowW * (1 - ADMINS_NAME_W - ADMINS_ID_W), _rowH], _level, _dim, ADMIN_TEXT, true, "right"] call EFUNC(tacpad,drawText);
    [_pane, [_pad, _y + _rowH - RULE_THIN * pixelH, _rowW, RULE_THIN * pixelH], _line] call EFUNC(tacpad,drawFill);
} forEach _people;
_pane ctrlSetScrollValues [GVAR(listScroll), -1];
