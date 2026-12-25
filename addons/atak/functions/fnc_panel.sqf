#include "script_component.hpp"
/*
 * Author: YonV
 * Opens, redraws or closes the ATAK's own panel: it slides in from the right
 * (FUNC(paneRect)), a header with its name and X, the body under it
 * (FUNC(panelDraw)). One window at a time: a panel closes an open app, and an
 * app opening closes the panel (XEH_postInit). Closing a reused tool panel
 * runs its own close (tacbft_devices mfTools: an armed drop or route stops).
 *
 * Arguments:
 * 0: The full screen <DISPLAY>
 * 1: Panel id, "" to close <STRING>
 * 2: Slide it in - false redraws the open panel's body in place <BOOL> (optional, default true)
 *
 * Return Value:
 * None
 *
 * Example:
 * [_display, "menu"] call tacbft_atak_fnc_panel
 *
 * Public: No
 */

params [["_display", displayNull, [displayNull]], ["_id", "", [""]], ["_slide", true, [false]]];

if (isNull _display) exitWith {};
private _was = GVAR(panel);

// IN PLACE: the open panel's body drawn again (a live NAV, a pick in a tool panel).
if (!_slide && _id isEqualTo _was && _id isNotEqualTo "") exitWith {
    private _body = _display getVariable [QGVAR(panelBody), controlNull];
    if (isNull _body) exitWith {};
    {ctrlDelete _x} forEach (allControls _body);
    // The body back to the pane's height to draw in, then cut to what it took (FUNC(panelFit)).
    _body ctrlSetPositionH ((_display getVariable [QGVAR(panelSize), [0, 0]]) # 1);
    _body ctrlCommit 0;
    [_display, _id, [_display, _id, _body] call FUNC(panelDraw)] call FUNC(panelFit);
    // The pressed row went with the redraw: the focus to the rows, not the
    // pane's ground (FUNC(focusIn); MARKS, user 2026-12-24: "a gray screen").
    [_display, _body] call FUNC(focusIn);
};

// The tool panel going stops what it armed.
if (_was isNotEqualTo "" && _was isNotEqualTo _id) then {
    private _tools = (createHashMapFromArray TOOL_PANELS) getOrDefault [_was, []];
    private _registry = missionNamespace getVariable [QEGVAR(devices,mfTools), createHashMap];
    {
        [_display] call ((_registry getOrDefault [_x, ["", 0, {}, {}, 0, {}]]) param [5, {}]);
    } forEach _tools;
};
ctrlDelete (_display getVariable [QGVAR(panelGroup), controlNull]);
GVAR(panel) = _id;
if (_id isEqualTo "") exitWith {};
if ((uiNamespace getVariable [QEGVAR(tacpad,appCurrent), ""]) isNotEqualTo "") then {
    [] call EFUNC(tacpad,appClose);
};

// The list panels narrow (FUNC(paneRect), PANE_NARROW).
private _rect = [_id] call FUNC(paneRect);
if (_rect isEqualTo []) exitWith {GVAR(panel) = ""};
_rect params ["", "", "_pw", "_ph"];
([_display getVariable [QGVAR(rect), _rect]] call FUNC(unit)) params ["_ux", "_uy"];

// Near-black (the theme's ground, nearly opaque), as the mock-up's pane.
private _ground = (["ground"] call EFUNC(tacpad,theme)) select [0, 3];
_ground pushBack PANE_ALPHA;
private _ink = ["ink"] call EFUNC(tacpad,theme);
private _line = ["line"] call EFUNC(tacpad,theme);

private _group = _display ctrlCreate [QEGVAR(tacpad,panel), -1];
_group ctrlSetPosition _rect;
_group ctrlCommit 0;
_display setVariable [QGVAR(panelGroup), _group];
_display setVariable [QGVAR(panelRect), _rect];
private _back = _display ctrlCreate [QEGVAR(tacpad,bodyPlain), -1, _group];
_back ctrlSetPosition [0, 0, _pw, _ph];
_back ctrlCommit 0;
[_back, [0, 0, _pw, _ph], _ground] call EFUNC(tacpad,drawFill);
// The rule on the side toward the map: the left, or the top under a panel's map (FUNC(paneRect)).
[_back, [[0, 0, RULE_THIN * pixelW, _ph], [0, 0, _pw, RULE_THIN * pixelH]] select GVAR(bmsPortrait), _line] call EFUNC(tacpad,drawFill);

// THE HEADER: the panel's name and X.
private _headH = (PANEL_HEAD_U * _uy) max LIST_ROW_ONE;
private _padX = PANEL_PAD_U * _ux;
private _title = ((APPS + [MENU_ITEM]) select {(_x # 0) isEqualTo _id}) param [0, ["", ""]];
[_back, [_padX, 0, _pw - _headH - 2 * _padX, _headH], _title # 1, _ink, TEXT_TITLE, true, "left", true] call EFUNC(tacpad,drawText);
private _closeBox = [_pw - _headH, 0, _headH, _headH];
[_back, _closeBox, PANEL_CLOSE, _ink, TEXT_TITLE, true, "center"] call EFUNC(tacpad,drawText);
[_back, _closeBox, {
    // Next frame: closing deletes this button.
    [{_this call FUNC(panel)}, [ctrlParent (_this select 0), ""]] call CBA_fnc_execNextFrame;
}] call EFUNC(tacpad,drawHit);
[_back, [_padX, _headH - RULE_THIN * pixelH, _pw - 2 * _padX, RULE_THIN * pixelH], _ink] call EFUNC(tacpad,drawFill);

// THE BODY, scrolling when it runs past the panel.
private _bodyH = _ph - _headH - RULE_THIN * pixelH;
private _body = _display ctrlCreate [QEGVAR(tacpad,body), -1, _group];
_body ctrlSetPosition [0, _headH + RULE_THIN * pixelH, _pw, _bodyH];
_body ctrlCommit 0;
_display setVariable [QGVAR(panelBody), _body];
private _size = [_pw - ([] call EFUNC(tacpad,scrollW)), _bodyH];
_display setVariable [QGVAR(panelSize), _size];
_display setVariable [QGVAR(panelHead), _headH + RULE_THIN * pixelH];
// A list panel only as tall as what it holds (FUNC(panelFit)).
[_display, _id, [_display, _id, _body] call FUNC(panelDraw)] call FUNC(panelFit);
// The button that opened it may have gone (a MENU tile): the focus to its rows (FUNC(focusIn)).
[_display, _body] call FUNC(focusIn);

// IN FROM THE RIGHT.
if (_slide) then {
    [_group] call FUNC(slideIn);
};
