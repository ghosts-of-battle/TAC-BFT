#include "script_component.hpp"
/*
 * Author: YonV
 * The reader's ground and frame, at its window's size now. On the tablet the
 * window is a pane, and while a message is written it stretches left over the
 * map (user, 2026-12-13: "text not fitting in the box, you can stretch left as
 * needed"); it goes back when the writing is done. Its nets column sits left of
 * the pane, over the map, all the time (PANE_MSG; user, 2026-12-20: "add the
 * nets here").
 *
 * MADE AGAIN ON EVERY REDRAW (FUNC(readerDraw)), with everything over it already
 * deleted. A ground kept from the last draw was the one thing left in the window
 * to take the focus of the button just pressed, and the engine draws what has
 * the focus on top: the pane went blank (user, 2026-12-13: "this screen is what
 * the net all vbutton gave me").
 *
 * Arguments:
 * 0: The reader's window <CONTROL>
 *
 * Return Value:
 * 0: The width the list is laid out against: the pane's own, however far it is
 *    stretched <NUMBER>
 * 1: The nets column's width on the tablet, 0 elsewhere <NUMBER>
 *
 * Example:
 * ([_shell] call tacbft_tacpad_fnc_readerGround) params ["_baseW", "_railW"]
 *
 * Public: No
 */

params [["_shell", controlNull, [controlNull]]];

if (isNull _shell) exitWith {[0, 0]};
private _rect = ctrlPosition _shell;
private _baseW = _rect # 2;
private _railW = 0;
private _handler = uiNamespace getVariable [QGVAR(paneHandler), {}];
if (_handler isNotEqualTo {}) then {
    private _pane = [[READER_APP] call FUNC(appPane)] call _handler;
    if (_pane isEqualTo []) exitWith {};
    _baseW = _pane # 2;
    _rect = [PANE_MSG] call _handler;
    _railW = ((_rect # 2 - _baseW) max 0) * READER_PANE_RAIL_K;
    if (GVAR(composeOn)) then {_rect = [PANE_COMPOSE] call _handler};
};

_shell ctrlSetPosition _rect;
_shell ctrlCommit 0;
ctrlDelete (_shell controlsGroupCtrl IDC_RD_GROUND);

_rect params ["", "", "_w", "_h"];
([] call FUNC(theme)) params ["_ground", "_ink"];
private _group = (ctrlParent _shell) ctrlCreate [QGVAR(panel), IDC_RD_GROUND, _shell];
_group ctrlSetPosition [0, 0, _w, _h];
_group ctrlCommit 0;
// SOLID INSIDE THE TABLET. The dialog has a backdrop dimming the world behind
// it; on the device the map is directly underneath, and a see-through ground
// would put the map's labels through the traffic.
private _fill = (ctrlParent _shell) ctrlCreate [QGVAR(fill), -1, _group];
_fill ctrlSetPosition [0, 0, _w, _h];
_fill ctrlSetBackgroundColor ([_ground, [_ground # 0, _ground # 1, _ground # 2, 1]] select HOST_DEVICE);
_fill ctrlCommit 0;
_fill ctrlAddEventHandler ["MouseButtonDown", {true}];
[_group, [0, 0, _w, _h], _ink, RULE_THICK] call FUNC(drawFrame);
[_baseW, _railW]
