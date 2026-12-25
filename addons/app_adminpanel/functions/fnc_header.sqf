#include "script_component.hpp"
/*
 * Author: YonV
 * The top bar (user, 2026-12-20: "the top bar form d with weather time ect
 * ect"): TAC//ADMIN, the server's FPS, AI and players, the mission's name,
 * then the server's pages - TIME / WEATHER, MISSION, MESSAGES, SERVER - and
 * CLOSE. A page opens in the right pane; pressed again it closes.
 *
 * Arguments:
 * 0: The top bar's pane <CONTROL>
 * 1: Row height <NUMBER>
 *
 * Return Value:
 * None
 *
 * Example:
 * [_head, _rowH] call tacbft_app_adminpanel_fnc_header
 *
 * Public: No
 */

params [["_pane", controlNull, [controlNull]], ["_rowH", 0, [0]]];

(ctrlPosition _pane) params ["", "", "_w"];
private _pad = PAD * HOST_W;
private _top = PAD * HOST_H;
private _ink = ["ink"] call EFUNC(tacpad,theme);
private _dim = ["dim"] call EFUNC(tacpad,theme);

GVAR(stats) params ["_fps", "_ai", "_players"];
private _fpsRgba = switch (true) do {
    case (_fps <= 0): {_dim};
    case (_fps > FPS_GOOD): {RGBA_GOOD};
    case (_fps > FPS_FAIR): {RGBA_FAIR};
    case (_fps > FPS_POOR): {RGBA_POOR};
    default {RGBA_BAD};
};
private _fpsText = ["SERVER - FPS", format ["SERVER %1 FPS", _fps]] select (_fps > 0);

[_pane, [_pad, _top, _w * 0.08, _rowH], APP_TITLE, _ink, TEXT_TITLE, true] call EFUNC(tacpad,drawText);
[_pane, [_w * 0.09, _top, _w * 0.1, _rowH], _fpsText, _fpsRgba, TEXT_BODY, false, "left", false, FONT_MONO] call EFUNC(tacpad,drawText);
[_pane, [_w * 0.2, _top, _w * 0.06, _rowH], format ["AI %1", _ai], _dim, TEXT_BODY, false, "left", false, FONT_MONO] call EFUNC(tacpad,drawText);
[_pane, [_w * 0.27, _top, _w * 0.09, _rowH], format ["PLAYERS %1", _players], _dim, TEXT_BODY, false, "left", false, FONT_MONO] call EFUNC(tacpad,drawText);

// The pages and CLOSE, from the right edge in.
private _page = uiNamespace getVariable [QGVAR(page), ""];
private _right = _w - _pad;
_right = _right - _w * TOP_CLOSE_W;
[_pane, [_right, _top, _w * TOP_CLOSE_W, _rowH], "CLOSE", {[] call EFUNC(tacpad,appClose)}] call FUNC(button);
private _pages = +TOP_PAGES;
reverse _pages;
private _shares = +TOP_PAGE_W;
reverse _shares;
{
    _x params ["_id", "_label"];
    if (_id isEqualTo "messages" && GVAR(unread) > 0) then {_label = format ["%1 %2", _label, GVAR(unread)]};
    private _bw = _w * (_shares # _forEachIndex);
    _right = _right - _pad - _bw;
    [_pane, [_right, _top, _bw, _rowH], _label, {
        params ["_id"];
        private _was = uiNamespace getVariable [QGVAR(page), ""];
        uiNamespace setVariable [QGVAR(page), ["", _id] select (_was isNotEqualTo _id)];
        if (_id isEqualTo "messages") then {GVAR(unread) = 0};
        [] call FUNC(redraw);
    }, [_id], _id isEqualTo _page] call FUNC(button);
} forEach _pages;

private _missionX = _w * 0.37;
[_pane, [_missionX, _top, (_right - _pad) - _missionX, _rowH], format ["MISSION: %1", toUpper briefingName], _dim, TEXT_BODY] call EFUNC(tacpad,drawText);
