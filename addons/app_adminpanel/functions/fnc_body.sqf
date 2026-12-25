#include "script_component.hpp"
/*
 * Author: YonV
 * A scrolling body inside a pane, for a list or a page longer than its room.
 *
 * Arguments:
 * 0: The pane <CONTROL>
 * 1: Position [x, y, w, h], relative to the pane <ARRAY>
 *
 * Return Value:
 * The body <CONTROL>
 *
 * Example:
 * [_pane, _rect] call tacbft_app_adminpanel_fnc_body
 *
 * Public: No
 */

params [["_pane", controlNull, [controlNull]], ["_rect", [0, 0, 0, 0], [[]], 4]];

private _body = (ctrlParent _pane) ctrlCreate [QEGVAR(tacpad,body), -1, _pane];
_body ctrlSetPosition _rect;
_body ctrlSetBackgroundColor [0, 0, 0, 0];
_body ctrlCommit 0;
_body
