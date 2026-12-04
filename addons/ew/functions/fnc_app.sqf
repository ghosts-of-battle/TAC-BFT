#include "script_component.hpp"
/*
 * Author: YonV
 * TAC//EW - the EW app (DESIGN_EW, DESIGN_TABLET_APPS), laid out as the
 * Military Container Systems EW / JAMMER screens (user, 2026-11-27) in the
 * tacpad's own theme, fonts and chrome. Six tabs over one frame:
 *
 *   OVERVIEW   his kit, the side's picture in numbers, the map layer switch,
 *              threat warnings and recent alerts (FUNC(appOverview))
 *   CONTROL    his jammer: the power switch and state, coverage, power
 *              system, one row per setting, decoys (FUNC(appControl))
 *   SPECTRUM   the spectrum where he stands and what is detected
 *              (FUNC(appSpectrum))
 *   INTERCEPT  every signal the side hears: lock one, map it, jam it
 *              (FUNC(appIntercept))
 *   RADAR      the MCS air picture, with the MCS compat (FUNC(appRadar))
 *   EP         his own sets: EMCON per set and how far each is heard
 *              (FUNC(appEp))
 *
 * Everything drawn comes from his slice (FUNC(publish)); every press goes to
 * the server, which owns the state, and comes back in the next slice. It
 * redraws itself every APP_REFRESH_S while the slice or the tab changed,
 * through the appAlive / appIdle pair every live app uses.
 *
 * Arguments (app handler):
 * 0: Map display <DISPLAY>
 *
 * Return Value:
 * None
 *
 * Example:
 * ["ew", [], true] call tacbft_tacpad_fnc_openApp
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]]];

if (isNull _display) exitWith {};

([_display, "EW - ELECTRONIC WARFARE", APP_W, APP_H] call EFUNC(tacpad,appFrame)) params ["", "_body"];
if (isNull _body) exitWith {};

private _rowH = ROW_H * EGVAR(tacpad,textScale) * EGVAR(tacpad,uiScale) * HOST_H;
private _w = (ctrlPosition _body) select 2;
private _pad = PAD * HOST_W;
private _padY = PAD * HOST_H;

// THE TABS, one row across the top.
private _tabs = TABS;
private _tabW = (_w - _pad) / count _tabs;
{
    [_body, [_pad + _forEachIndex * _tabW, _padY, _tabW - _pad, _rowH], _x, _forEachIndex isEqualTo GVAR(tab), {
        params ["_ctrl"];
        GVAR(tab) = _ctrl getVariable [QGVAR(data), TAB_OVERVIEW];
        {[APP_ID] call EFUNC(tacpad,openApp)} call CBA_fnc_execNextFrame;
    }, _forEachIndex] call FUNC(appButton);
} forEach _tabs;

private _top = _padY * 2 + _rowH;
[_body, [0, _top, _w, RULE_THICK * pixelH], ["ink"] call EFUNC(tacpad,theme)] call EFUNC(tacpad,drawFill);
_top = _top + _padY * 2;

// RADAR is MCS's picture, not the EW slice: it draws without one.
if (GVAR(mine) isEqualTo [] && GVAR(tab) isNotEqualTo TAB_RADAR) then {
    [_body, [_pad, _top, _w - 2 * _pad, _rowH], "NO EW PICTURE YET", ["accentText"] call EFUNC(tacpad,theme), TEXT_TITLE, true] call EFUNC(tacpad,drawText);
    [_body, [_pad, _top + _rowH, _w - 2 * _pad, _rowH], "THE SERVER SENDS ONE EVERY DF TICK - EW NEEDS THE RF CORE RUNNING", ["muted"] call EFUNC(tacpad,theme), TEXT_BODY] call EFUNC(tacpad,drawText);
} else {
    switch (GVAR(tab)) do {
        case TAB_CONTROL: {[_body, _top] call FUNC(appControl)};
        case TAB_SPECTRUM: {[_body, _top] call FUNC(appSpectrum)};
        case TAB_INTERCEPT: {[_body, _top] call FUNC(appIntercept)};
        case TAB_RADAR: {[_body, _top] call FUNC(appRadar)};
        case TAB_EP: {[_body, _top] call FUNC(appEp)};
        default {[_body, _top] call FUNC(appOverview)};
    };
};

// What this draw is OF, so the loop redraws only on a change.
uiNamespace setVariable [QGVAR(drawn), [] call FUNC(appSeen)];

if (GVAR(pfh) >= 0) exitWith {};
GVAR(pfh) = [{
    params ["", "_handle"];
    if !([APP_ID] call EFUNC(tacpad,appAlive)) exitWith {
        [_handle] call CBA_fnc_removePerFrameHandler;
        GVAR(pfh) = -1;
    };
    if !([] call EFUNC(tacpad,appIdle)) exitWith {};
    if (([] call FUNC(appSeen)) isEqualTo (uiNamespace getVariable [QGVAR(drawn), ""])) exitWith {};
    [APP_ID] call EFUNC(tacpad,openApp);
}, APP_REFRESH_S, []] call CBA_fnc_addPerFrameHandler;
