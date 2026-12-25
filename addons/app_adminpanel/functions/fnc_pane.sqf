#include "script_component.hpp"
/*
 * Author: YonV
 * One of the panel's panes on the host: a group with a solid ground and a
 * frame, owned by the suite so a close sweeps it (tacbft_tacpad_fnc_appClose),
 * and kept in the panel's list so the next draw deletes it.
 *
 * Arguments:
 * 0: The host display <DISPLAY>
 * 1: Position [x, y, w, h] in screen units <ARRAY>
 *
 * Return Value:
 * The pane <CONTROL>
 *
 * Example:
 * [_display, _rect] call tacbft_app_adminpanel_fnc_pane
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]], ["_rect", [0, 0, 0, 0], [[]], 4]];

_rect params ["", "", "_w", "_h"];
private _pane = _display ctrlCreate [QEGVAR(tacpad,panel), -1];
_pane setVariable [QEGVAR(tacpad,owned), true];
_pane ctrlSetPosition _rect;
_pane ctrlCommit 0;

private _ground = ["ground"] call EFUNC(tacpad,theme);
[_pane, [0, 0, _w, _h], [_ground # 0, _ground # 1, _ground # 2, 1]] call EFUNC(tacpad,drawFill);
[_pane, [0, 0, _w, _h], ["line"] call EFUNC(tacpad,theme), RULE_THIN] call EFUNC(tacpad,drawFrame);

(uiNamespace getVariable [QGVAR(groups), []]) pushBack _pane;
_pane
