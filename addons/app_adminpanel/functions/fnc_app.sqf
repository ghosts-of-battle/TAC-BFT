#include "script_component.hpp"
/*
 * Author: YonV
 * The admin panel (user, 2026-12-20: layout E with D's top bar). Over the live
 * BFT map: the top bar across, the list of everything you can pick on the
 * left, what you do to the man you picked on the right, and the code box at
 * the foot of the map between them. The map in the middle stays live: a press
 * there picks or moves (FUNC(mapClick)).
 *
 * The panes are separate groups so the map between them takes the presses.
 * The top bar is the suite's app group (its CLOSE, tacbft_tacpad_fnc_appIdle);
 * the others are owned by the suite and swept when it closes.
 *
 * Arguments:
 * 0: The host display <DISPLAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_display, "adminpanel", []] call tacbft_app_adminpanel_fnc_app
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]]];

if (isNull _display) exitWith {};

{ctrlDelete _x} forEach (uiNamespace getVariable [QGVAR(groups), []]);
uiNamespace setVariable [QGVAR(groups), []];
private _old = uiNamespace getVariable [QEGVAR(tacpad,appGroup), controlNull];
if (!isNull _old) then {ctrlDelete _old};

if !([] call FUNC(allowed)) exitWith {[] call EFUNC(tacpad,appClose)};

([_display] call FUNC(area)) params ["_ax", "_ay", "_aw", "_ah"];
private _gx = PAD * HOST_W;
private _gy = PAD * HOST_H;
private _rowH = ROW_H_SCREEN * ROW_K;

// THE TOP BAR, the suite's app group.
private _headH = _rowH + 2 * _gy;
private _head = [_display, [_ax + _gx, _ay + _gy, _aw - 2 * _gx, _headH]] call FUNC(pane);
uiNamespace setVariable [QEGVAR(tacpad,appGroup), _head];
[_head, _rowH] call FUNC(header);

private _top = _ay + 2 * _gy + _headH;
private _h = _ay + _ah - _gy - _top;
private _lw = _aw * LEFT_W;
private _rw = _aw * RIGHT_W;

[[_display, [_ax + _gx, _top, _lw, _h]] call FUNC(pane), _rowH] call FUNC(left);
[[_display, [_ax + _aw - _gx - _rw, _top, _rw, _h]] call FUNC(pane), _rowH] call FUNC(right);

private _mx = _ax + 2 * _gx + _lw;
private _mw = _aw - 4 * _gx - _lw - _rw;
private _codeH = CODE_ROWS * (_rowH + _gy) + _gy;
[[_display, [_mx, _ay + _ah - _gy - _codeH, _mw, _codeH]] call FUNC(pane), _rowH] call FUNC(code);

// THE MAP IS THE PANEL'S while it is open: a press there picks or moves, it
// does not close the app or open the map's own menus.
uiNamespace setVariable [QEGVAR(tacpad,appMapClaim), APP_ID];
[_display] call FUNC(mapHooks);
[] call FUNC(drawListUpdate);
[] call FUNC(refreshStart);
